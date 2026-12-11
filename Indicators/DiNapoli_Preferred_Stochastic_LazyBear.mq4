#property strict
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_color1 Aqua
#property indicator_color2 Red
#property indicator_level1 70
#property indicator_level2 30

double StochasticBuffer[];
double SignalBuffer[];

int OnInit()
{
   IndicatorShortName("DiNapoli Preferred Stochastic [LazyBear]");
   SetIndexBuffer(0, StochasticBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SignalBuffer, INDICATOR_DATA);
   ArraySetAsSeries(StochasticBuffer, true);
   ArraySetAsSeries(SignalBuffer, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 2, clrDeepSkyBlue);
   SetIndexLabel(0, "Dinapoli Stoch");
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 2, clrRed);
   SetIndexLabel(1, "Signal");
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);
   if(rates_total < 8) return 0;
   for(int i = rates_total - 1; i >= 0; --i)
   {
      if(i + 7 >= rates_total)
      {
         StochasticBuffer[i] = EMPTY_VALUE;
         SignalBuffer[i] = EMPTY_VALUE;
         continue;
      }

      int lowIndex = iLowest(NULL, 0, MODE_LOW, 8, i);
      int highIndex = iHighest(NULL, 0, MODE_HIGH, 8, i);
      double lowest = low[lowIndex];
      double highest = high[highIndex];
      double fast = (highest != lowest) ? (close[i] - lowest) / (highest - lowest) * 100.0 : 0.0;
      double priorR = (i + 1 < rates_total && StochasticBuffer[i + 1] != EMPTY_VALUE)
                      ? StochasticBuffer[i + 1] : 0.0;
      double r = priorR + (fast - priorR) / 3.0;
      double priorS = (i + 1 < rates_total && SignalBuffer[i + 1] != EMPTY_VALUE)
                      ? SignalBuffer[i + 1] : 0.0;
      StochasticBuffer[i] = r;
      SignalBuffer[i] = priorS + (r - priorS) / 3.0;
   }
   return rates_total;
}
