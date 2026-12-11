# IQ Option Lua indicator ports for MetaTrader 4

The ZIP in this repository contains 27 MQL4 custom-indicator sources and the
shared `MrManiCore.mqh` helper. The same sources are available under
`Indicators/`.

These are source files (`.mq4`), not compiled `.ex4` binaries. Compile them
with MetaEditor and place them in MetaTrader 4's `MQL4/Indicators` folder.
They run in MetaTrader 4 only; they do not connect to IQ Option or its OTC
quote feed. Some platform-specific drawing and higher-timeframe behavior is
approximated; see the conversion notes in `Indicators/`.

No indicator is a guarantee of accuracy or profit. Compilation and live/chart
equivalence were not verified in MetaEditor.

Upstream source: https://github.com/sumanblack666/IQ-Option-Lua-scripts
The upstream README describes its project as MIT-licensed, but its referenced
`LICENSE` file was not available when checked. No separate license is added
here.
