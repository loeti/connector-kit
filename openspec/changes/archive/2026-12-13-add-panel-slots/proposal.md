# Proposal

## Why

A panel (plywood, acrylic, …) that rests lengthwise along a stock stiffens it, but today a
connector has nothing to hold such a panel. Two walls on the outside of a straight connector
form a slot the panel slides into, so the connector holds the stock and the panel at once.

## What Changes

- Straight connectors with at least one arm (adapter with stop, extension) can carry **panel
  slots**: two parallel walls on an outer side face, running along the stock over the whole
  connector length.
- Any of the four side faces can carry a slot, at most one per face.
- Each slot's outer wall is flush with the outside edge of its face: away from a single
  neighbouring slot, so two slots form a box corner, and otherwise the edge in the positive
  direction across the face, so opposite slots line up.
- Screw holes on a slotted face are centered in the slot.
- Screws stay off an arm's outer sides, where its gussets and corner panels sit flush.
- Corners and tees can hold a panel in the corner between two perpendicular arms: both arms get a
  slot on their faces towards each other, flush with the outer side where the gusset sits; the
  gusset stays and replaces the outer slot walls. Measured over the connectors, the panel is cut like the
  stock along its edges.
- Sizing rules: the slot is as wide as the panel plus the clearance, its walls are as thick as
  the socket wall. The panel thickness defaults to half the socket's outer size and is capped at
  the stock size; the slot depth defaults to half the stock size.
- Panel slots are ignored on connectors where they don't apply: corners, tees and the reducing
  sleeve.
- The customizer offers the slots only on straight connectors with arms, with one toggle per
  side face plus panel thickness and slot depth.
- Like the inserted stock, the panel in each slot can be shown as reference geometry that isn't
  printed ("Show panel").

Non-goals:
- Panels standing on top of the arms of a corner (an L-shaped wall), which would need a slot
  that turns around the hub.
- A slot along the straight side of a tee (for example −Y of a tee −X/+X/+Y).
- Panel slots on the reducing sleeve.

## Capabilities

### New Capabilities
- `panel-slots`: where panel slots may appear on a connector, how they are sized and placed,
  and when they are ignored.

### Modified Capabilities
- `customizer`: new parameters for panel slots on straight connectors and for panels between
  arms on corners and tees.
- `screws`: screws avoid the outer sides of an arm; a second screw only goes opposite if that face is free.
- `gussets`: a pair of arms that holds a panel keeps its gusset, which replaces the outer slot walls.

## Impact

- ConnectorKit: a new component for the slot walls, new configuration values, and a placement
  rule in the layout. The default configuration has no slots, so existing connectors and the
  published default model are unchanged.
- Connectors executable: new customizer parameters.
- Previews: a preview of the new component.
- Cut lengths are unaffected: the slots sit on the outside and don't change where the stock stops.
