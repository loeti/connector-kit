## MODIFIED Requirements

### Requirement: Screws in a slot
A screw hole on a face that carries a slot SHALL be centered on the wider of the face's two parts,
at the same position along the socket as without the slot: the slot, or the free part from the
slot's inner wall to the opposite edge; the slot on a tie. A screw in the slot is driven before the
panel goes in, but a thin panel's slot is too narrow for its countersink, while the free part then
has room.

#### Scenario: Screw on a slotted face
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z
- **THEN** the slot (13.7) is wider than the free part (27 − 2 × 2.4 − 13.7 = 8.5), so each
  socket's screw hole on +Z is centered in the slot at x = 13.5 − 2.4 − 13.7 / 2 = 4.25 instead of
  x = 0

#### Scenario: Screw beside a thin panel's slot
- **WHEN** the same connector's panel on +Z is 4 thick, so its slot is 4.2 wide
- **THEN** the free part (27 − 2 × 2.4 − 4.2 = 18) is wider, so each screw hole on +Z is centered
  on it at x = −(2.4 + 4.2 / 2) = −4.5

#### Scenario: Screw on a face without a slot
- **WHEN** the same connector has two screws per arm, so the second one goes on −Z
- **THEN** the screw holes on −Z stay centered at x = 0

### Requirement: Screws in a gable slot
A rafter screw on a face with a gable slot SHALL go on the wider of the face's two parts, like a
screw on any slotted face, because the screw head must sit between the slot walls or on the free
part beside them.

#### Scenario: Rafter screw with gable panel
- **WHEN** a gable ridge connector has one screw per arm and a gable panel on −Y with the default
  panel
- **THEN** each rafter screw lies 13.5 − 2.4 − 13.7 / 2 = 4.25 from the rafter axis towards −Y, in
  the slot

#### Scenario: Rafter screw beside a thin gable panel
- **WHEN** the same connector's gable panel is 4 thick
- **THEN** each rafter screw lies 2.4 + 4.2 / 2 = 4.5 from the rafter axis towards +Y, on the free
  part beside the slot

### Requirement: Rules use the thickness of their own panel
Every rule that depends on the panel thickness SHALL use the thickness of the panel in question:
slot width, screw position in a slot and the reference panel. The outer wall SHALL stay flush with
the outside, so a different thickness only moves the inner wall and panels of different thickness
still lie flush with the outside of the box.

#### Scenario: Screw in a thinner slot
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z whose panel is 12 thick
- **THEN** the slot (12.2) is wider than the free part (27 − 2 × 2.4 − 12.2 = 10), and each
  socket's screw hole on +Z is centered in it at x = 13.5 − 2.4 − 12.2 / 2 = 5.0

#### Scenario: Reference panel of a thicker floor
- **WHEN** a connector has arms +X and +Y with the default sizes and a panel between them that is
  18 thick, shown 50 beyond the hub
- **THEN** the panel spans x = 13.5 … 63.5, y = 13.5 … 63.5 and z = −11 … 7, and doesn't overlap
  the connector

### Requirement: Roof and gable panel thickness
A roof connector SHALL be able to override the shared panel thickness separately for the roof
panels and for the gable panel, because a gable wall is often thinner than the roof skin. Each
override SHALL follow the stock-size cap, and the roof slots, roof slot start, roof panel end and
roof panel length SHALL use the roof panel thickness, while the gable slots, gable foot and rafter
screw offset SHALL use the gable panel thickness.

#### Scenario: Thinner gable panel
- **WHEN** a ridge connector at 30° with the default socket has roof panels, a gable panel on −Y
  that is 8 thick, and one screw per arm
- **THEN** its roof panel slots are 13.7 wide, its gable slots are 8.2 wide, and each rafter screw
  lies on the wider free part (27 − 2 × 2.4 − 8.2 = 14), 2.4 + 8.2 / 2 = 6.5 from the rafter axis
  towards +Y

#### Scenario: Foot of a thinner gable panel
- **WHEN** an eave connector with the default socket has a gable panel on −Y that is 8 thick
- **THEN** its foot lies at y = −13.5 … −0.5, as wide as 2.4 + 8.2 + 2.4 = 13.0

#### Scenario: Roof panel override like a shared thickness
- **WHEN** an eave connector at 30° has roof panels with a roof panel override of 10, and a second
  one has a shared panel thickness of 10 and no override
- **THEN** both have the same roof slot start, roof panel end and roof panel length for a box 600
  wide, and the roof panel lies 1.0 … 11.0 from the rafter axis on the roof's outer side
