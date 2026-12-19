# Design

## Context

See proposal.md for the motivation. The eave connector already has a `CornerShoe` component: two
walls, one fixed on +X and one on the gable side, with a collar above the corner, sized from the
socket dimensions by `RoofLayout.cornerShoe`. Box connectors are built by `Connector` from a
`ConnectorLayout`, which resolves the configuration into components; rules that ignore an invalid
choice (such as the pass-through axis) are resolved there, not in the component.

## Goals / Non-Goals

**Goals:**
- One shoe component for any set of walls on side faces, used by box connectors and the eave's
  corner shoe.
- The shoe follows the box connector's bottom outline, including the arms along X and Y.

**Non-Goals:**
- Shoes for anything that isn't a connector of the same socket below, such as other crates or bare
  stock (the saddle covers stock under the roof).
- Shoes on faces other than the bottom, or on ridge connectors.

## Decisions

### A general `Shoe` component; `CornerShoe` built from it
`Shoe` takes the connector's bottom footprint (an X range and a Y range), the set of wall faces
(±X, ±Y), gap, wall thickness, depth and top. A wall on a face lies at that face's footprint
bound, runs along the other range, and on a side where a neighbouring wall exists it is extended
to that wall's outside. The collar runs along the same range from the face to the wall's outside.
`CornerShoe` keeps its public API and becomes a `Shoe` with the footprint `−hub/2…hub/2` ×
`lengthAlongY` and the walls {+X, gable side}, so the existing corner shoe tests guard the
refactor.

Alternative: a separate box shoe next to `CornerShoe`. Rejected, because the two would duplicate
the wall, corner and collar geometry, which is the part that has to stay identical for stacked
connectors and roofs to line up.

### Configuration: `ShoeOptions` on `ConnectorConfiguration`
`ConnectorConfiguration.shoe: ShoeOptions?` (default `nil`) with `walls: Set<DirectionalAxis<D3>>`
and `depth: Double?` (`nil` for half the stock size), like `CornerShoeOptions`. The layout resolves
`shoeWalls`: empty without arms, with an arm towards −Z or a panel slot on −Z; otherwise the
requested ±X/±Y faces without an arm and without a side-face panel slot. Invalid walls are
ignored, like an ignored pass-through axis, so a configuration never traps.

### Footprint and top from the layout
The footprint is `extent(along: .x)` × `extent(along: .y)` and the top is
`extent(along: .z).lowerBound`, so the same rule covers corners, tees, extensions along X or Y and
an adapter along +Z (whose bottom is the stop lip). Gussets and panels between arms stay inside
the hub's outer faces, so they never meet a wall.

### Order in `Connector.body`
The shoe joins the union before the cavities are subtracted, like the eave's shoe. Screw holes sit
in the middle of the arm faces, above the collar (z ≥ −3.2 for M3 against the collar's top at
−8.7), so they don't cut it; the one-piece test guards this.

### Customizer
The switches "Shoe wall on …" follow the panel slot and panel-between-arms parameters, because a
slot on a face removes that face's switch. "Shoe depth" reuses the half-stock/custom pattern of the
eave's shoe depth.

### Print orientation
A box connector prints on its flat bottom today. With a shoe the bottom is no longer flat, so the
README recommends printing it on the outer side of a wall (e.g. −X for the stacking corner): the
wall lies on the bed, the collar joins it, and only a 2.5 mm step between the wall and the face
above needs support. Printing on the walls' bottom edges would need support under the whole
bottom.

## Risks / Trade-offs

- [The shoe walls stick out 2.5 mm beyond the box's outside at the joint] → Accepted, like the eave
  corner shoe; they hide the joint between the boxes.
- [Refactoring `CornerShoe` could shift the roof's shoe] → Existing `CornerShoe`/roof tests stay
  unchanged and must pass; compare its volume and bounds before and after.
- [A wall on a face with a panel between arms that isn't flush with the outside] → Panels between
  arms are flush with the outside and stay inside the faces; the one-piece and overlap tests with
  panels on guard it.
