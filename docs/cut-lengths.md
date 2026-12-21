# Cut lengths

Plan a frame by its outer size, measured over the connectors. Each stock is then cut shorter by
how far the stock ends from the connector's outer face: the hub size, 27 mm by default.

For a box of 1000 × 600 × 500 mm with three-way corners, every stock loses 2 × 27 = 54 mm:

| Edges | Count | Cut length |
|---|---|---|
| 1000 | 4 | 946 mm |
| 600 | 4 | 546 mm |
| 500 | 4 | 446 mm |

Where a dimension is measured to the center of a connector, such as a tee within a side, subtract
half the hub (13.5 mm) at that end instead. An extension adds no length: its 1 mm stop lip is
within the cutting tolerance, so two stocks of 1000 mm make 2000 mm. With "Show cut lengths" on,
the customizer shows these values for the current parameters, and the rules are specified in
[cut-lengths](../openspec/specs/cut-lengths/spec.md).

[← Connector Kit](../README.md)
