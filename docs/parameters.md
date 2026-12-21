# Parameters

The parameters of the [customizer](https://loeti.github.io/connector-kit/). It offers only those that apply to the current connector, so many appear only after a switch above them is on.

| Parameter | Default | Description |
|---|---|---|
| Stock size | 22 mm | Width of the square stock |
| Clearance | 0.2 mm | Total play between stock and socket (both sides combined); also added to the screw holes |
| Socket depth | 25 mm | How far the stock goes into each socket |
| Wall sizing | Outer size | Size the sockets by their outer size or by their wall thickness |
| Outer size / Wall thickness | 27 mm / 2.4 mm | The value for the chosen wall sizing |
| Minimum wall thickness | 1.2 mm | The wall is never thinner than this |
| Arm towards ±X/±Y/±Z | +X, +Y, +Z | Which arms the connector has |
| Pass-through | None | Axis along which the stock runs straight through; only applies with arms in both directions along it, or without any arms (reducing sleeve) |
| Gussets | On | Quarter-disc plates between perpendicular arms |
| Gusset overhang | 8 mm | How far the gusset's arc bulges into the corner between the arms; gussets end at the socket ends |
| Screws | M3 | Countersunk screw (M2–M6) or none |
| Screws per arm | 1 | One or two screws per socket |
| Screws in … arm | On | One switch per arm while there are screws; off leaves out the arm's screw holes, for stock that is glued in |
| Panel slot on … | Off | One switch per side face; only offered on straight connectors with arms |
| Panel between … and … | Off | One switch per pair of perpendicular arms on corners and tees; the gusset forms the slot's outer side |
| Panel thickness | Half the socket size | Panel thickness for the slots of box and roof connectors, or a custom value; capped at the stock size |
| Thickness of panel … | Same as panels | One per switched-on slot or panel between arms: the shared panel thickness, or a custom value for this panel only; capped at the stock size |
| Slot depth | Half the stock size | How far the panel goes into the slot, or a custom value |
| Shoe wall on … | Off | One switch per side face that can take a wall: no arm or panel slot on it, and none towards −Z |
| Shoe depth | Half the stock size | While a shoe wall is on: how far the walls reach down over the connector below, or a custom value |
| Connector type | Box connector | Box, ridge or eave connector; the parameters below "Outer size" apply to box connectors, the roof parameters to ridge and eave connectors |
| Roof pitch | 30° | Angle of the rafters, 15° to 60° |
| Ridge/Eave beam towards ±Y | Both on | Beam arms of a roof connector; switch one off at a gable |
| Eave support | Saddle | Saddle, corner shoe, box corner or none |
| Saddle depth / Saddle screw | Half the stock size / Off | How far the saddle reaches down over the box's stock, and an optional screw through its outer wall |
| Gable side / Shoe depth | −Y / Half the stock size | The box end of the gable for a corner shoe or box corner, and how far the corner shoe's walls reach down |
| Box stock along the gable end / along the eave | On / On | Arms of a box corner for the box's top stock: towards −X under the rafter, and along the eave under the eave beam; with either, the box corner also offers gussets and "Panel between …" like a box connector |
| Roof panels | Off | Slots for the roof panels on the rafter faces towards a beam arm |
| Gable panel | None | Slot for the gable wall under the rafters on −Y or +Y; a switch on a corner shoe, which sets the side |
| Roof panel thickness / Gable panel thickness | Same as panels | While roof panels or a gable panel are on: the shared panel thickness, or a custom value for these panels only |
| Box width | 600 mm | While the cut lengths are shown: outer width of the box, for the rafter and panel cut lengths in the description |
| Box height | 500 mm | While the cut lengths are shown: height of the box over its connectors, for the size of a gable wall that continues as the box end wall |
| Show stock | Off | Shows the inserted stock as reference; it isn't printed |
| Show panel | Off | Shows the panel in each slot as reference; it isn't printed |
| Show cut lengths | Off | Adds the cut lengths of the stock and the panels to the description; off, it stays short so the parameters stay in view |

[← Connector Kit](../README.md)
