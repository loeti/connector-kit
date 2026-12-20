# Tasks

## 1. Customizer

- [x] 1.1 "Show cut lengths" (off) in `ConnectorParameters`; the description contains the box or roof report only while it is on, otherwise a hint to the switch; the ignored pass-through note stays without the report and isn't repeated with it (`CutLengthReport.ignoredPassThroughNote`); "Box width" and "Box height" read only while the report is shown; verify with the built customizer (WASM run headless): default corner offers the switch off and no cut lengths, pass-through X on the corner shows the note once with and without the switch, ridge connector without the switch offers no "Box width", with it the report states 303.8
- [x] 1.2 README: parameter table row "Show cut lengths", the roof's "Box width"/"Box height" rows and the mentions of "the customizer shows these values"
