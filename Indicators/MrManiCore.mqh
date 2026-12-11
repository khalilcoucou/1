double MrManiWma(const double &values[], const int shift, const int period,
                 const int rates_total)
{
   if(period <= 0 || shift + period > rates_total) return(EMPTY_VALUE);
   double weighted = 0.0, weights = 0.0;
   for(int k = 0; k < period; ++k)
   {
      double weight = period - k;
      weighted += values[shift + k] * weight;
      weights += weight;
   }
   return(weighted / weights);
}

double MrManiHull(const double &close[], const int shift, const int period,
                  const int rates_total)
{
   int half = MathMax(1, period / 2);
   int root = MathMax(1, (int)MathRound(MathSqrt(period)));
   if(shift + half + root > rates_total || shift + period + root > rates_total)
      return(EMPTY_VALUE);
   double weighted = 0.0, weights = 0.0;
   for(int k = 0; k < root; ++k)
   {
      double shortWma = MrManiWma(close, shift + k, half, rates_total);
      double longWma = MrManiWma(close, shift + k, period, rates_total);
      double weight = root - k;
      weighted += (2.0 * shortWma - longWma) * weight;
      weights += weight;
   }
   return(weighted / weights);
}

void FillMrMani(const int rates_total, const double &high[], const double &low[],
                const double &close[], double &ema13[], double &ema21[],
                double &hma[], double &buy[], double &sell[])
{
   double e8[], e5OfE8[], highEma[], lowEma[], signal[];
   ArrayResize(e8, rates_total);
   ArrayResize(e5OfE8, rates_total);
   ArrayResize(highEma, rates_total);
   ArrayResize(lowEma, rates_total);
   ArrayResize(signal, rates_total);
   ArraySetAsSeries(e8, true);
   ArraySetAsSeries(e5OfE8, true);
   ArraySetAsSeries(highEma, true);
   ArraySetAsSeries(lowEma, true);
   ArraySetAsSeries(signal, true);
   double alpha8 = 2.0 / 9.0;
   double alpha5 = 2.0 / 6.0;

   for(int i = rates_total - 1; i >= 0; --i)
   {
      ema13[i] = iMA(NULL, 0, 13, 0, MODE_EMA, PRICE_CLOSE, i);
      ema21[i] = iMA(NULL, 0, 21, 0, MODE_EMA, PRICE_CLOSE, i);
      hma[i] = MrManiHull(close, i, 30, rates_total);
      buy[i] = EMPTY_VALUE;
      sell[i] = EMPTY_VALUE;

      e8[i] = (i + 1 < rates_total) ?
         alpha8 * close[i] + (1.0 - alpha8) * e8[i + 1] : close[i];
      e5OfE8[i] = (i + 1 < rates_total) ?
         alpha5 * e8[i] + (1.0 - alpha5) * e5OfE8[i + 1] : e8[i];
      double dema = 2.0 * e8[i] - e5OfE8[i];

      double maxLowClose = -1.0e100;
      double minHighClose = 1.0e100;
      for(int k = 0; k < 5 && i + k < rates_total; ++k)
         maxLowClose = MathMax(maxLowClose, (low[i + k] + close[i + k]) / 2.0);
      for(int k = 0; k < 8 && i + k < rates_total; ++k)
         minHighClose = MathMin(minHighClose, (high[i + k] + close[i + k]) / 2.0);
      highEma[i] = (i + 1 < rates_total) ?
         alpha5 * maxLowClose + (1.0 - alpha5) * highEma[i + 1] : maxLowClose;
      lowEma[i] = (i + 1 < rates_total) ?
         alpha8 * minHighClose + (1.0 - alpha8) * lowEma[i + 1] : minHighClose;
      signal[i] = (close[i] > dema) ? MathMax(highEma[i], lowEma[i]) :
                                      MathMin(highEma[i], lowEma[i]);

      if(i + 2 >= rates_total || hma[i] == EMPTY_VALUE) continue;
      bool rising = ema13[i] > ema13[i + 1] && ema13[i + 1] > ema13[i + 2];
      bool falling = ema13[i] < ema13[i + 1] && ema13[i + 1] < ema13[i + 2];
      bool callSignal = close[i] > dema && signal[i] > low[i] &&
         signal[i] - signal[i + 1] > signal[i + 1] - signal[i + 2];
      bool putSignal = close[i] < dema && signal[i] < high[i] &&
         signal[i + 1] - signal[i] > signal[i + 2] - signal[i + 1];
      if(callSignal && rising) buy[i] = low[i] - 2 * _Point;
      if(putSignal && falling) sell[i] = high[i] + 2 * _Point;
   }
}
