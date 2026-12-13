# Spec Delta

## MODIFIED Requirements

### Requirement: Several screws per arm
With more than one screw per arm, screws SHALL alternate between the preferred face and the face
opposite it (if that one can take a screw too, so isn't an outer side) and be spread evenly along
the socket (at 1/(n+1), 2/(n+1), …), so that screws entering from opposite sides don't meet.

#### Scenario: Two screws
- **WHEN** a straight coupler along Y has two screws per arm
- **THEN** each arm has a screw on +Z at one third and a screw on −Z at two thirds of its depth

#### Scenario: Two screws in a corner
- **WHEN** a connector has arms +X, +Y and +Z with gussets and two screws per arm
- **THEN** the +X arm has both screws on +Z, because −Z holds the gusset of +X/+Y

### Requirement: Preferred face for a screw
Unless an arm specifies its screws, screws SHALL go on the first face in the order top (+Z), back
(+Y), right (+X), front (−Y), left (−X), bottom (−Z), skipping faces along the arm's own axis
and the arm's outer sides, where its gussets and corner panels sit flush. The top is easiest to
reach; the outer sides face the outside of a frame or box. An arm has at most two outer sides, so
a face is always left.

#### Scenario: Three-way corner
- **WHEN** a connector has arms +X, +Y and +Z with gussets
- **THEN** the screws of the +X and +Y arms go on top, and the screw of the +Z arm goes on +Y

#### Scenario: Arms in all six directions
- **WHEN** a connector has arms in all six directions
- **THEN** the +X arm's screw goes on top

#### Scenario: Gusset on top
- **WHEN** a connector has arms +X, +Y and −Z with gussets, so the gusset of +X/+Y sits on top
- **THEN** the +X arm's screw goes on +Y and the +Y arm's screw on +X; without gussets both go on
  top

#### Scenario: Corner panel without a gusset
- **WHEN** a connector has arms +X, +Y, +Z and −Z, no gussets, two screws per arm and a panel
  between +X and +Y, which sits on −Z
- **THEN** the +X arm has both screws on +Z
