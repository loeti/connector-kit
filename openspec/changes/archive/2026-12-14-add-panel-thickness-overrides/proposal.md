# Proposal

## Why

A connector holds all its panels at one thickness today, but real boxes and roofs mix them: a
thick floor plate carries the load while the walls can be thinner, and a gable wall is often
thinner than the roof skin. Each panel's slot should fit the panel that goes into it, without
giving up the shared default.

## What Changes

- Each panel of a box connector can override the panel thickness: each side-face slot by its face,
  and each panel between arms by its arm pair. Without an override, a panel keeps the connector's
  shared panel thickness (default: half the socket's outer size).
- A roof connector can override the thickness of the roof panels and of the gable panel separately.
- An override follows the same cap as the shared thickness: at most the stock size.
- The slot of each panel is as wide as that panel plus the clearance. Its outer wall stays flush
  with the outside, so a different thickness only moves the inner wall.
- Everything that depends on the panel thickness uses the thickness of its own panel: screws
  centered in a slot, reference panels, the roof slot start and roof panel end (and so the roof
  panel length), the gable foot width and the rafter screw offset.
- Slot depth stays shared by all panels of a connector.
- Customizer: the shared "Panel thickness" stays. For each switched-on side-face slot, panel
  between arms, roof panel and gable panel, it offers a thickness choice "Same as panels" (default)
  or a custom value, so the default model doesn't change.
- The roof cut-length report states the roof panel and gable panel thickness separately when they
  differ.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `panel-slots`: per-panel thickness override for side-face slots, panels between arms, roof
  panels and gable panels, and which rules use the thickness of their own panel.
- `customizer`: per-panel thickness parameters and the roof report's panel thicknesses.

## Impact

- `PanelSlots` gets optional thicknesses per face and per arm pair; `RoofPanels` gets optional
  roof and gable panel thicknesses. Both are additive with `nil`/empty defaults, so existing
  callers and models are unchanged.
- `ConnectorLayout+PanelSlots` and `RoofLayout+Panels` resolve a `PanelSizing` per panel instead
  of one per connector; `RoofCutLengthReport` reports both thicknesses.
- `ParametricConnector` gets the per-panel thickness parameters.
- Tests, the "Box with roof" preview (optionally a thicker floor), README parameter table.
