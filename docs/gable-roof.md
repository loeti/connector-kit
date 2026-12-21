# Gable roof

A box can carry a gable roof, removable or fixed. Set "Connector type" to a ridge or an eave connector;
the [roof connectors](../openspec/specs/roof-connectors/spec.md) take the rafters at the roof pitch,
15° to 60°, and the ridge and eave beams along the box's length.

![A box with walls and a gable roof with roof panels and gable walls, a ridge connector, an eave connector with a saddle, and an eave connector with a corner shoe](../Images/roof.png)

| Connector | Joins | Rests on |
|---|---|---|
| Ridge connector | two rafters at the ridge, and the ridge beam (one arm at a gable, two in between) | the rafters |
| Eave connector with a saddle | a rafter and the eave beam | a channel over the box's top stock, between the corners |
| Eave connector with a corner shoe | a gable rafter and the eave beam | the flat top of a box's top corner, with walls around its two outer faces |
| Eave connector on a box corner | a gable rafter, the eave beam, the box's post and, optionally, its top stock along the gable end and along the eave | nothing: the box's top corner is part of it |

- **Removable:** saddle and corner shoe hold the roof without screws, so it lifts off. A screw
  through the outer saddle wall can fix it.
- **Gables flush with the box:** the corner shoe puts the gable rafters right above the box's top
  corners. Set "Gable side" to the box end the gable is at: each roof needs two corner-shoe
  connectors for −Y and two for +Y. The same eave connector, turned 180°, fits the other eave.
- **One height:** every eave connector's hub stands at the height of the corners' top, so gables
  on corner shoes and intermediate rafters on saddles line up.
- **Intermediate rafters** go anywhere along the box on saddles, for example around a vent in a
  greenhouse roof.
- **Roof panels:** with "Roof panels" on, each rafter gets a slot on the faces towards a beam
  arm, flush with the roof's outer side, so a panel fills the field between two rafter pairs,
  like a box wall. The slots and the panel stop short of the beam socket, so an open strip stays
  along the ridge.
- **Gable walls:** "Gable panel" puts a slot under each rafter on the gable side; a pentagon panel
  closes the gable, 2.5 mm inside the box end. The eave connectors get a foot under the panel's
  lower corners, so the gable wall lifts off with the roof. On a corner shoe the gable side is the
  shoe's.
  Panel thickness and slot depth are shared with the box panel slots; "Roof panel thickness" and
  "Gable panel thickness" can give each its own, such as a gable wall thinner than the roof skin.
- **Fixed roof on a box corner:** with "Eave support" set to "Box corner", the eave connector and
  the box's top corner are one part, the eave hub right on top of the corner's hub, where a +Z arm
  would be. The roof stays on the box, and all heights and cut lengths stay as with a corner shoe.
  The post (−Z) is always there; "Box stock along the gable end" (−X, under the rafter) and "Box
  stock along the eave" (under the eave beam) can each be switched off. The box part has the box
  connector's gussets, panels between arms and screws.
- **Side wall up to the eave beam:** on a box corner without the stock along the eave, "Side wall
  between … and −Z" puts slots under the eave beam and on the post, flush with the outside, so the
  box's side wall reaches up to the eave beam. Cut it one hub taller than a wall under the box's
  top stock: 473 mm for a box 500 mm high.
- **Inside and outside:** the gable side sets the box corner's outside: +X, the gable side and the
  top. Gussets and corner panels sit flush with these sides and screws stay off them, whichever
  box stock is switched off.
- **Gable wall down to the floor:** on a box corner without the stock along the gable end, the
  gable wall continues down as the box end wall, one panel. The post gets a slot on its −X face
  in line with the gable slot, so the panel's vertical edge runs along the post; its base sits in
  the lower corners' "Panel between …" slots. The eave part doesn't hold it downwards. "Box height"
  gives its size: for a box 600 × 500 at 30°, 545.8 mm wide and 636.2 mm high with 478.6 mm
  vertical edges.
- **Print orientation:** print the ridge connector upside down, on its flat top, and an eave
  connector on its outer side (+X), where hub, beam sockets and saddle wall form one face. On a box
  corner the box's hub, the post and the stock along the eave lie in the same face.

For a box 600 mm wide over its outside at 30°, cut the rafters to 303.8 mm; the roof rises
192.4 mm above the box's corners. The roof panels are 295.1 mm long along the rafters and, across
them, as long as the beams between their rafter pairs; the gable wall is a pentagon 545.8 mm wide
and 160.7 mm high with 3.1 mm vertical edges. With "Show cut lengths" on, the customizer shows these
values for the current pitch and box width.

[← Connector Kit](../README.md)
