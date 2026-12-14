## ADDED Requirements

### Requirement: Panel thickness per panel
Each panel of a box connector SHALL be able to override the shared panel thickness: a side-face
slot by its face, a panel between arms by its arm pair. Without an override a panel uses the shared
thickness. Mixed panels are common, such as a thick floor plate with thinner walls, and each slot
must fit its own panel. An override for a face or pair without a panel SHALL be ignored.

#### Scenario: Thicker floor in a box corner
- **WHEN** a connector has arms +X, +Y and +Z, the default sizes, no gussets, panels between all
  three pairs, and the panel between +X and +Y is 18 thick
- **THEN** the slots of the panel between +X and +Y are 18.2 wide with walls at z = −13.5 … −11.1
  and z = 7.1 … 9.5, and the slots of the panel between +X and +Z are still 13.7 wide with walls
  at y = −13.5 … −11.1 and y = 2.6 … 5

#### Scenario: Thinner wall on a box edge
- **WHEN** a connector has arms −X and +X, the default sizes, slots on +Y and +Z, and the panel on
  +Y is 10 thick
- **THEN** the +Y slot is 10.2 wide with walls at z = −13.5 … −11.1 and z = −0.9 … 1.5, and the
  +Z slot keeps its walls at y = −13.5 … −11.1 and y = 2.6 … 5

#### Scenario: Override next to a custom shared thickness
- **WHEN** a connector has arms +X, +Y and +Z, a shared panel thickness of 10, panels between all
  three pairs, and the panel between +X and +Y is 18 thick
- **THEN** the panel between +X and +Y has 18.2 wide slots and the two other panels have 10.2 wide
  slots

#### Scenario: Override without a panel
- **WHEN** a connector has arms −X and +X, a slot on +Z only, and an override of 10 for +Y
- **THEN** it has the same volume as the same connector without the override

#### Scenario: Override equal to the shared thickness
- **WHEN** a connector has a slot on +Z with an override of 13.5 and the default shared thickness
  of 13.5
- **THEN** it has the same volume as the same connector without the override

### Requirement: Overridden thickness is capped at the stock size
A panel's overridden thickness SHALL be capped at the stock size like the shared thickness, because
a wider slot would overhang the socket face no matter which panel it holds.

#### Scenario: Oversized override
- **WHEN** a connector for 22 mm stock has a slot on +Z whose panel is set to 30 thick
- **THEN** the connector is the same as with that panel set to 22 thick, and the slot is
  2.4 + 22.2 + 2.4 = 27 wide over both walls

### Requirement: Rules use the thickness of their own panel
Every rule that depends on the panel thickness SHALL use the thickness of the panel in question:
slot width, screw position in a slot and the reference panel. The outer wall SHALL stay flush with
the outside, so a different thickness only moves the inner wall and panels of different thickness
still lie flush with the outside of the box.

#### Scenario: Screw in a thinner slot
- **WHEN** a connector has arms −Y and +Y with the default sizes, M3 screws, one screw per arm and
  a slot on +Z whose panel is 10 thick
- **THEN** each socket's screw hole on +Z is centered at x = 13.5 − 2.4 − 10.2 / 2 = 6.0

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
  lies 13.5 − 2.4 − 8.2 / 2 = 7.0 from the rafter axis towards −Y

#### Scenario: Foot of a thinner gable panel
- **WHEN** an eave connector with the default socket has a gable panel on −Y that is 8 thick
- **THEN** its foot lies at y = −13.5 … −0.5, as wide as 2.4 + 8.2 + 2.4 = 13.0

#### Scenario: Roof panel override like a shared thickness
- **WHEN** an eave connector at 30° has roof panels with a roof panel override of 10, and a second
  one has a shared panel thickness of 10 and no override
- **THEN** both have the same roof slot start, roof panel end and roof panel length for a box 600
  wide, and the roof panel lies 1.0 … 11.0 from the rafter axis on the roof's outer side
