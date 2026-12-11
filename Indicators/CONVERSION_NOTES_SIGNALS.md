# Lua-to-MQL4 conversion notes

These are source-only custom indicators. They do not execute trades or access a network. They are formula translations, not claims of accuracy or profitability.

## Files and material limitations

- `Keltner_Channel_Stochastic.mq4` — preserves the EMA/SMA-selectable typical-price center, ATR channel, stochastic thresholds and signal conditions. The source's fill region is not reproduced; channel lines and arrows are.
- `MACD_vs_BB_Indicator.mq4` — uses simple moving averages for the 8/21 MACD and 40-period, 2-deviation bands. The Lua source computes crossover booleans but never plots them; this translation likewise does not add signal arrows. Fill colors are rendered when MACD is outside the bands; its static narrow zero-area tint is omitted.
- `Momentum_VMA_KitKat_Cross.mq4` — uses the three Hull-style weighted-average formulas, the source's exact-value equality marker, and the two `value_when` resistance/support occurrences. The source's `plot` offsets of `-1` are retained as MQL4 index shifts.
- `Quadratic_Semaphore.mq4` — retains the source's literal `S11/S12/S22`, coefficient, and denominator expressions rather than substituting a conventional quadratic regression. These expressions are unusual and may not represent a valid quadratic least-squares fit. Calculations with invalid square roots or a zero/invalid denominator are skipped. The source's `return` statements inside each counting loop would terminate evaluation on the first qualifying comparison; they are omitted so the stated comparisons can be counted. Its ranges test `p+1` comparisons while signals require a count equal to `p`; this is retained. Signals appear on the confirmation bar because the source plots at offset 0. No signal is inferred when required regression data is invalid.
- `Squeeze_Momentum_v2.mq4` — preserves the BB/Keltner squeeze tests and linear-regression momentum. Its declared source selection is unused by the Lua formulas, which hardcode close. The source's full-window background fill and dynamic momentum color are not reproduced; squeeze states are shown as colored markers at zero, with momentum and its SMA signal line.
- `SSL_Channel_Heikin_Ashi_Source.mq4` — the Lua title mentions Heikin-Ashi, but its formulas use chart `close`, `high`, and `low` directly. The conversion retains those actual formulas; it does not synthesize Heikin-Ashi prices.
- `Simple_Reversal_Point.mq4` — preserves the candle tests and the three shifted 50-bar extreme comparisons. It waits until enough history exists to evaluate every comparison.
- `Strategy_MACD_vs_BB_Signal.mq4` — preserves the 8/21 SMA MACD, 40-period bands, cross-back signal conditions, and adds arrows for the source's plotted buy/sell booleans. Its source plots MACD/bands on the price chart despite their non-price scale; the conversion keeps that overlay choice.
- `Support_and_Resistance.mq4` — preserves the 21-bar default and the latest qualifying rolling high/low, drawing levels only while the stored value is unchanged.

MQL4 indicator rendering and numerical equivalence could not be verified in MetaEditor: no `.ex4` compilation environment was available. Review/compile in the intended MetaTrader 4 build before use.
