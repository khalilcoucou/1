# IQ Option Lua indicator ports

These are MQL4 source ports (`.mq4`), not compiled `.ex4` files. Copy the
indicator sources and `MrManiCore.mqh` into MetaTrader 4's
`MQL4/Indicators` folder, open each `.mq4` in MetaEditor, and compile it there.
They run in MetaTrader 4, not inside IQ Option, and do not connect to IQ Option
or its OTC quote feed.

IQ Option scripts use a Lua-based charting API that differs from MQL4. The
ports reproduce indicator calculations and chart signals where practical;
platform-specific fills, UI controls, alerts, and some higher-timeframe
behavior may differ. `pivot_points.lua` uses yearly data on weekly/monthly
charts; the port approximates this with monthly data. Check each indicator
visually against its original before relying on it.

No source in this folder places trades. A successful compile or a signal is
not evidence of accuracy or profitability. OTC quotes and candle data can
differ between platforms, and 1-minute binary options are especially risky.

`.ex4` output must be generated locally with MetaEditor; it is not included.
