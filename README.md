# Connector Kit

3D-printable connectors for square stock, such as 22 × 22 mm wooden battens. Print the
connectors, cut the battens and plug them together into frames, boxes and roofs; sheets such as
plywood slide into slots on the connectors and become the walls. Every part is parametric, built
with [Cadova](https://github.com/tomasf/Cadova).

![The whole kit, each connector in its own colour. Back row: a box corner with a shoe for stacking, a ridge connector, and eave connectors on a saddle, on a corner shoe and on a box corner. Front row: a three-way corner, an extension, a tee, a cross with a post, a box corner and a box edge with slots for walls](Images/kit.png)

**[Open the customizer](https://loeti.github.io/connector-kit/)** to set the parameters, preview
the connector in 3D and download a 3MF file for your slicer. It runs entirely in your browser.

## What's in the kit

Three connector types join the battens:

| Type | Joins |
|---|---|
| **Box connector** | Battens along up to six directions: extensions, corners, tees, crosses and reducing sleeves |
| **Ridge connector** | Two rafters at the ridge of a gable roof, and the ridge beam |
| **Eave connector** | A rafter and the eave beam, resting on the box below or printed in one with its top corner |

On top of that, the connectors hold **walls**: slots take a panel along a batten, between two
arms of a corner, between the rafters and under the gable rafters. **Shoes** under a box's bottom
connectors let it stand on another box.

![An extension holding two panels at a box edge, a corner holding a frame infill, a tee holding two panels, and a three-way corner holding the three sides of a box](Images/panels.png)

## What you can build

- **Frames and racks** from battens alone, joined end to end, at corners and at tees.
- **Boxes with walls**, a floor and a lid, from storage boxes to the carcass of a cabinet.
- **Stacking boxes** that stand on each other and lift straight off.
- **A box with a gable roof**, removable or fixed, with roof panels and gable walls, such as a
  greenhouse or a small shed.

![A box with walls and a gable roof with roof panels and gable walls, a ridge connector, an eave connector with a saddle, and an eave connector with a corner shoe](Images/roof.png)

## Getting started

1. Open the [customizer](https://loeti.github.io/connector-kit/) and choose the connector type.
2. Set the stock size to your battens, then switch on the arms, panels and screws you need.
3. Switch on "Show cut lengths" to see how long to cut the battens and panels.
4. Download the 3MF file and print it.

## Documentation

- [Box connectors, panels and stacking](docs/box-connectors.md): the constructions, with sizes
  for 22 mm battens
- [Gable roof](docs/gable-roof.md): ridge and eave connectors, roof panels and gable walls
- [Cut lengths](docs/cut-lengths.md): how long to cut the battens for a frame of a given size
- [Parameters](docs/parameters.md): every parameter of the customizer
- [Using the library](docs/library.md): connectors in your own Cadova project
- [Development](docs/development.md): building, tests, previews, and the sizing rules and specs

## License

[MIT](LICENSE)
