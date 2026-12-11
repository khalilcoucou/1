#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Red
#property indicator_color2 Green

input int ArrowGapPoints = 10;

double ShortSignalBuffer[];
double LongSignalBuffer[];

int OnInit()
{
   IndicatorShortName("EMA Strong Trend Market");
   SetIndexBuffer(0, ShortSignalBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, LongSignalBuffer, INDICATOR_DATA);
   ArraySetAsSeries(ShortSignalBuffer, true);
   ArraySetAsSeries(LongSignalBuffer, true);
   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, 2, clrRed);
   SetIndexArrow(0, 251);
   SetIndexLabel(0, "Short");
   SetIndexEmptyValue(0, EMPTY_VALUE);
   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 2, clrLimeGreen);
   SetIndexArrow(1, 251);
   SetIndexLabel(1, "Long");
   SetIndexEmptyValue(1, EMPTY_VALUE);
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
   if(rates_total < 5) return 0;
   int limit = (prev_calculated > 0) ? rates_total - prev_calculated + 1 : rates_total - 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      ShortSignalBuffer[i] = EMPTY_VALUE;
      LongSignalBuffer[i] = EMPTY_VALUE;
      if(i + 1 >= rates_total) continue;

      double highEma = iMA(NULL, 0, 3, 0, MODE_EMA, PRICE_HIGH, i);
      double lowEma = iMA(NULL, 0, 3, 0, MODE_EMA, PRICE_LOW, i);
      double previousHighEma = iMA(NULL, 0, 3, 0, MODE_EMA, PRICE_HIGH, i + 1);
      double previousLowEma = iMA(NULL, 0, 3, 0, MODE_EMA, PRICE_LOW, i + 1);
      double midpoint = (highEma + lowEma) * 0.5;

      if(previousHighEma > midpoint && previousLowEma > midpoint)
         ShortSignalBuffer[i] = high[i] + ArrowGapPoints * Point;
      if(previousHighEma < midpoint && previousLowEma < midpoint)
         LongSignalBuffer[i] = low[i] - ArrowGapPoints * Point;
   }
   return rates_total;
}
