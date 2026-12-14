# Design

## Context

`PanelSizing` (Rules) turns a connector's optional panel thickness and slot depth into the slot
width, wall thickness and slot depth, with the stock-size cap. `ConnectorLayout+PanelSlots` and
`RoofLayout+Panels` each build one `PanelSizing` per connector (`panelSizing`) and use it for every
slot, reference panel and derived rule. `PanelSlot` already carries its own `slotWidth`, and the
screw rule centers a screw with `center(of: slot)`, which reads that per-slot width. So once each
slot gets the right width, box screws follow without changes.

Where the thickness is read today:

- Box: `sideFaceSlots`, `cornerPanelSlots` (slot width), `sideFacePanelPieces`,
  `cornerPanelPieces` (panel thickness).
- Roof, roof panel: `roofSlotRange`, `roofPanelRange` (and through them `roofSlotStart`,
  `roofPanelEnd`, `roofPanelLength`), `roofPanelSlots`, `RoofCutLengthReport`.
- Roof, gable panel: `gableSlot`, `gableFoot`, `rafterScrewOffset`, the gable piece in
  `panelPieces(for:)`.
- Slot depth only: `RoofLayout.swift` (cavity reach) and `gableBaseLift` (wall thickness only);
  both stay on the shared sizing.

## Goals / Non-Goals

**Goals:**
- Resolve one `PanelSizing` per panel, with the cap applied to the override too.
- Additive API: existing callers, tests and the default customizer model are unchanged.

**Non-Goals:**
- Slot depth per panel. It stays shared; nothing in the request needs it.
- Different thicknesses for the two slots of one panel between arms. They hold the same panel.
- Overrides per rafter or per roof side. A roof connector's roof panels share one thickness.

## Decisions

### Overrides as dictionaries next to the existing lists
`PanelSlots` gets `faceThicknesses: [DirectionalAxis<D3>: Double]` and
`betweenArmsThicknesses: [ArmPair: Double]`, both empty by default, as new init parameters with
defaults. A key without a matching entry in `faces` / `betweenArms` (or one the layout drops) has
no effect, because the layout only looks up the panels it builds.

Alternatives: turning `faces` and `betweenArms` into lists of request structs that each carry an
optional thickness. That keeps face and thickness together but breaks every caller and the
existing tests for a rarely used option. A single dictionary keyed by an enum
(`.face(…)` / `.between(…)`) adds a type for little gain over two maps that mirror the two lists.

`RoofPanels` gets `roofPanelThickness: Double?` and `gablePanelThickness: Double?`, `nil` by
default.

### Resolve sizing per panel in the layouts
`PanelSizing` stays as it is. The layouts add lookups that pass `override ?? shared` into it:

- `ConnectorLayout.panelSizing(for face:)` and `panelSizing(for pair:)`.
- `RoofLayout.roofPanelSizing` and `gablePanelSizing`.

`panelSizing` / `panelThickness` / `panelSlotDepth` stay as the shared values: slot depth is
shared, and existing tests read them. Each place listed in Context switches to the lookup of its
own panel. The cap lives in `PanelSizing`, so overrides are capped without extra code.

`sideFacePanelPieces` currently reads the connector's `panelThickness`; it uses the face's sizing
instead. `cornerPanelPieces` uses the pair's sizing.

### Customizer: a choice per switched-on panel, next to its switch
A new `PanelThicknessOverride` choice (`Same as panels`, `Custom`) and a helper
`thicknessOverride(for name:) -> Double?` declare "Thickness of panel …" and, if custom,
"Custom thickness of panel …" (0.5…100 mm, step 0.5, default 13.5, described as capped at the
stock size). The helper is called right after a switch that is on, so the choice sits next to its
panel and is only offered for panels that exist. Names follow the switches: "Thickness of panel on
+Y", "Thickness of panel between +X and +Y", "Roof panel thickness", "Gable panel thickness".

The shared "Panel thickness" stays and is the "Same as panels" value. Declaring the override after
the switch, before the shared parameters, is fine: Cadova orders parameters by declaration, and
the panel-local choice reads best next to the panel.

### Report both roof thicknesses
The roof panel line reports `roofPanelSizing.panelThickness`; the gable line gets "The slots take
a panel … mm thick." with `gablePanelSizing.panelThickness`. Reporting it in each line is simpler
than a conditional "if they differ" sentence, and each line then describes its own sheet.

## Risks / Trade-offs

- [Many parameters on a six-arm connector with all twelve panels] → each override is only offered
  for a switched-on panel and defaults to "Same as panels"; collapsed to one choice per panel.
- [A thick floor's inner wall rises far up the arm face, e.g. 18 thick → wall top at z = 9.5]
  → it stays on its own face, like the existing maximum-thickness case (22 → walls flush with both
  face edges), which already passes the one-piece and no-overlap tests.
- [Roof panel thickness changes the slot start and so the roof panel length] → the length is
  computed from `roofPanelSizing` in both siblings (`sibling(_:)` copies the configuration,
  including the overrides), tested against a shared thickness of the same value.
