# eave-box-corners Specification

## Purpose

An eave connector joined to a box's top corner in one printed part, for a gable roof that stays on
the box: where the box part sits, which of its stock is optional, its gussets, panels and screws,
and the gable wall continued down as the box end wall.

## Requirements

### Requirement: Box corner under the eave hub
An eave connector on a box corner SHALL be one part with a box's top corner whose hub lies directly
under the eave hub, centered and touching it, in place of the corner's +Z arm, because the eave hub
then stands at the height of the top of the box's corners like on a corner shoe, and rafters, beams
and panels keep their sizes.

#### Scenario: Hub of the box part
- **WHEN** an eave connector with the default socket stands on a box corner
- **THEN** the box part's hub is centered at (0, 0, −27) and spans z = −40.5 … −13.5, and the eave
  hub spans z = −13.5 … 13.5

### Requirement: Arms of the box part
The box part SHALL always have the post, an arm towards −Z. Its arm along the gable end, towards −X
under the rafter, and its arm along the eave, on Y away from the gable side, SHALL each be optional,
because a box can end below the eave beam or the gable without its own top stock there.

#### Scenario: Gable on −Y with both stocks
- **WHEN** the gable side is −Y and both stocks of the box part are on
- **THEN** the box part has arms −Z, −X and +Y, its +Y socket lies directly under the eave beam
  socket towards +Y

#### Scenario: Gable on +Y without the stock along the eave
- **WHEN** the gable side is +Y and only the stock along the gable end is on
- **THEN** the box part has arms −Z and −X

### Requirement: Full hub with the post alone
The box part SHALL keep a full hub as large as a socket's outer size even when the post is its
only arm, because the eave hub stands on it and the post's stock stops at it like in a corner.

#### Scenario: Post only
- **WHEN** both stocks of the box part are off, with the default socket
- **THEN** the post socket runs from z = −40.5 to −65.5 and the box part's hub spans 27 × 27 × 27

### Requirement: The gable side defines the box part's outside
The box part's outer sides SHALL be +X, the gable side and +Z, whichever of its arms are on,
because the eave connector's frame fixes where the box's outside is, while the box rule would
derive it from the arms and put it inside the box when an arm along that axis is missing.

#### Scenario: Gable on +Y without the stock along the eave
- **WHEN** the gable side is +Y and only the stock along the gable end is on, with gussets and a
  panel between −X and −Z
- **THEN** the gusset and the panel are flush with +Y, not with −Y

#### Scenario: Without the stock along the gable end
- **WHEN** the gable side is −Y and only the stock along the eave is on, with gussets and a panel
  between +Y and −Z
- **THEN** the gusset and the panel are flush with +X, not with −X

### Requirement: Gussets and panels of the box part
The box part SHALL follow the box connector's rules for gussets and panels between its arms, with
its outer sides fixed by the gable side, because they are the box's outside and nothing of the
eave part reaches below the eave hub's underside there.

#### Scenario: Gussets with both stocks
- **WHEN** the gable side is −Y, both stocks are on and gussets are on
- **THEN** the pair −X/−Z has a gusset flush with −Y, the pair +Y/−Z one flush with +X, and the
  pair −X/+Y one flush with the box part's top at z = −13.5

#### Scenario: Box end wall in the plane of the gable wall
- **WHEN** a panel between −X and −Z and a gable panel on −Y are on, with the default panel
- **THEN** both panels lie at y = −11.0 … 2.5, so the box end wall and the gable wall are flush

#### Scenario: Box end wall on a +Y gable without the stock along the eave
- **WHEN** the gable side is +Y, only the stock along the gable end is on, and a panel between −X
  and −Z and a gable panel are on, with the default panel
- **THEN** both panels lie at y = −2.5 … 11.0

### Requirement: No screws on the box part's outside
Screws in the box part's sockets SHALL follow the box connector's screw rules, and SHALL NOT go on
its outer sides +X, the gable side and +Z, even without gussets or panels, because +X and the gable
side face the outside of the box and the eave part sits on +Z.

#### Scenario: Without the stock along the eave
- **WHEN** the gable side is −Y, only the stock along the gable end is on, with one screw per arm
- **THEN** the −X arm's screw is on its +Y face, not on top, and the post's screw is on its +Y face

#### Scenario: Both stocks
- **WHEN** both stocks are on with one screw per arm and the gable side −Y
- **THEN** the −X arm's screw is on +Y, the +Y arm's on −X and the post's on +Y

#### Scenario: Without gussets
- **WHEN** both stocks are on without gussets, with one screw per arm and the gable side −Y
- **THEN** the +Y arm's screw is on −X, not on +X, and the −X arm's on +Y, not on −Y

#### Scenario: Gable on +Y without the stock along the eave
- **WHEN** the gable side is +Y and only the stock along the gable end is on, with one screw per arm
- **THEN** the −X arm's screw and the post's are on −Y

### Requirement: Side wall up to the eave beam
Without the stock along the eave, a requested panel between the eave direction and the post SHALL
be the box's side wall reaching up to the eave beam, held by a slot on the post's face towards the
eave, from its socket end to the eave hub's underside, and one under the eave beam socket, both
flush with +X and sized like a panel slot, because the eave beam then closes the box side on top.

#### Scenario: Side wall of the default panel
- **WHEN** the gable side is −Y, the stock along the eave is off and the side wall is on, with the
  default panel
- **THEN** the slot walls span x = −5.0 … 13.5 with the opening x = −2.6 … 11.1, on the post from
  z = −65.5 to −13.5 for y = 13.5 … 24.5, and under the eave beam from y = 13.5 to 38.5 for
  z = −24.5 … −13.5

#### Scenario: Post screw in the side wall's slot
- **WHEN** that side wall is on with one M3 screw per arm
- **THEN** the post's screw is on +Y, centered in the 13.7 slot, 4.25 towards +X

#### Scenario: With the stock along the eave
- **WHEN** the stock along the eave is on and a panel between +Y and −Z is requested
- **THEN** it is a regular panel between arms and there is no slot under the eave beam

### Requirement: Gable foot on the gable end stock
With a gable panel and the stock along the gable end, the gable foot SHALL stay as on any eave
connector, lying on that stock's socket, because the gable wall stands on it and the box end wall
below is a separate panel.

#### Scenario: Gable panel with both stocks
- **WHEN** the gable side is −Y, the gable panel is on and both stocks are on
- **THEN** the foot spans x = −38.5 … −13.5 and z = −13.5 … −11.1 on top of the −X socket

### Requirement: Gable wall continued as the box end wall
With a gable panel and without the stock along the gable end, the part SHALL have no gable foot and
SHALL carry a slot on the post's −X face, its outer wall flush with the gable side, sized like the
gable slot and running from the post's socket end along the box hub up to the eave hub's underside,
because the gable wall then continues down as the box end wall in one panel. The panel is not held
towards −Z by this part; the box's lower corner holds its bottom.

#### Scenario: Post slot of the default panel
- **WHEN** the gable side is −Y, the gable panel is on with the default panel and the stock along
  the gable end is off
- **THEN** the slot's walls span y = −13.5 … 5.0 and x = −13.5 … −24.5, its opening
  y = −11.1 … 2.6, from z = −65.5 to −13.5, where the gable slots end, and there is no foot

#### Scenario: No gable panel
- **WHEN** the gable panel is off and the stock along the gable end is off
- **THEN** the post has no slot on −X

### Requirement: Eave box corner is one printable piece
An eave connector on a box corner SHALL be a single connected solid that none of its stock
overlaps, the box part's stock included, because it is printed in one piece.

#### Scenario: Every combination of the box stock
- **WHEN** an eave connector at 30° on a box corner is built with each combination of the two box
  stocks, with and without gussets and gable panel, and its rafter, beams and box stock are
  intersected with it
- **THEN** it is one piece and each intersection has no volume

### Requirement: Print orientation of the eave box corner
The +X face of the eave hub, the eave beam sockets, the box hub, the post and the stock along the
eave SHALL lie in one plane, because the part is printed on that side like an eave connector.

#### Scenario: Flat +X side
- **WHEN** an eave connector with the default socket stands on a box corner with both stocks
- **THEN** no part of it reaches beyond x = 13.5
