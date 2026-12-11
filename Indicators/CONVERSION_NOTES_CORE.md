# Lua to MQL4 conversion notes

Source conversions in this folder are `.mq4` indicator files only; no executable build was available.

- `BO_Indicator.mq4`: preserves the Bollinger %B, smoothed gain/loss RSI, CCI, previous-bar EMA filter, and BUY/SELL conditions. The Lua RSI references its Bollinger period/method despite declaring unused RSI-specific settings; this port follows the expressions actually used. Flat/zero-width calculations are guarded; built-in deviation and initialization may differ slightly from IQ Option.
- `BinaryMT2.mq4`: uses MT4's built-in Wilder-style RSI and ADX/+DI/-DI values in the original pivot/divergence tests. Platform indicator initialization can differ slightly from the Lua `rma`/`fixnan` implementation.
- `Consecutive_Candle_Count.mq4`: renders the counts as positive/negative histogram bars. The first loaded candle has no predecessor, so both counts start at zero there.
- `DiNapoli_MACD_LazyBear.mq4`: implements the three recursive filters and plots the signal line with a positive/negative histogram. Recursive filters start from zero, matching the source's `nz` fallback; initial-history values therefore depend on chart history.
- `DiNapoli_Preferred_Stochastic_LazyBear.mq4`: preserves the 8-bar raw stochastic and recursive 3-step smoothers. The source's translucent 90-to-10 background fill is omitted; 70/30 reference levels remain.
- `EMA_Strong_Trend_Market.mq4`: preserves the EMA(3) high/low midpoint comparisons. Cross markers stand in for the Lua x-cross shapes; the second test's numeric `close` is treated as true when nonzero.
- `Engulfing_Bars.mq4`: preserves the strict two-candle engulfing comparisons and plots equivalent chart arrows.
- `Follow_Line_Indicator.mq4`: preserves the Bollinger breakout, ATR/no-ATR trailing line, direction changes, and signal locations. Emoji labels are represented by arrows; platform alerts and emoji text are not reproduced. MT4 standard-deviation initialization may differ from Pine.
- `KC.mq4`: preserves the typical-price Keltner center, Wilder ATR offset, stochastic thresholds, and signals. The source's configurable channel fill is omitted; channel visibility and color are retained. The source stochastic helper's exact platform-specific source semantics are not explicit, so this uses the selected price against the rolling high/low range.

All conversions are chart indicators and contain no order execution, network access, account access, or martingale logic. Source-level review was performed, but compilation and chart-by-chart numerical comparison remain unverified.
