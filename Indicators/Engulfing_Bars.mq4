#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Red
#property indicator_color2 Green

input int ArrowGapPoints = 10;

double BearishBuffer[];
double BullishBuffer[];

int OnInit()
{
   IndicatorShortName("Engulfing Bars");
   SetIndexBuffer(0, BearishBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, BullishBuffer, INDICATOR_DATA);
   ArraySetAsSeries(BearishBuffer, true);
   ArraySetAsSeries(BullishBuffer, true);
   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, 1, clrRed);
   SetIndexArrow(0, 234);
   SetIndexLabel(0, "Bearish Engulfing");
   SetIndexEmptyValue(0, EMPTY_VALUE);
   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 1, clrLimeGreen);
   SetIndexArrow(1, 233);
   SetIndexLabel(1, "Bullish Engulfing");
   SetIndexEmptyValue(1, EMPTY_VALUE);
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   ArraySetAsSeries(open, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);
   if(rates_total < 2) return 0;
   int limit = (prev_calculated > 0) ? rates_total - prev_calculated + 1 : rates_total - 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      BearishBuffer[i] = EMPTY_VALUE;
      BullishBuffer[i] = EMPTY_VALUE;
      if(i + 1 >= rates_total) continue;

      bool bearish = close[i + 1] > open[i + 1] && open[i] > close[i]
                     && open[i] >= close[i + 1] && open[i + 1] >= close[i]
                     && open[i] - close[i] > close[i + 1] - open[i + 1];
      bool bullish = open[i + 1] > close[i + 1] && close[i] > open[i]
                     && close[i] >= open[i + 1] && close[i + 1] >= open[i]
                     && close[i] - open[i] > open[i + 1] - close[i + 1];
      if(bearish) BearishBuffer[i] = high[i] + ArrowGapPoints * Point;
      if(bullish) BullishBuffer[i] = low[i] - ArrowGapPoints * Point;
   }
   return rates_total;
}
