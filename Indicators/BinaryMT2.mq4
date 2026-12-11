#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Green
#property indicator_color2 Red

input int ArrowGapPoints = 10;

double BuyBuffer[];
double SellBuffer[];

int OnInit()
{
   IndicatorShortName("BinaryMT2");
   SetIndexBuffer(0, BuyBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SellBuffer, INDICATOR_DATA);
   ArraySetAsSeries(BuyBuffer, true);
   ArraySetAsSeries(SellBuffer, true);
   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, 1, clrLimeGreen);
   SetIndexArrow(0, 233);
   SetIndexLabel(0, "BUY");
   SetIndexEmptyValue(0, EMPTY_VALUE);
   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 1, clrRed);
   SetIndexArrow(1, 234);
   SetIndexLabel(1, "SELL");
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
   ArraySetAsSeries(close, true);
   if(rates_total < 18) return 0;
   int limit = (prev_calculated > 0) ? rates_total - prev_calculated + 1 : rates_total - 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      BuyBuffer[i] = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;
      if(i + 3 >= rates_total) continue;

      double plus = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_PLUSDI, i);
      double minus = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_MINUSDI, i);
      double plus1 = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_PLUSDI, i + 1);
      double minus1 = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_MINUSDI, i + 1);
      double plus2 = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_PLUSDI, i + 2);
      double minus2 = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_MINUSDI, i + 2);
      double adx = iADX(NULL, 0, 14, PRICE_CLOSE, MODE_MAIN, i);
      double rsi = iRSI(NULL, 0, 14, PRICE_CLOSE, i);
      double rsi1 = iRSI(NULL, 0, 14, PRICE_CLOSE, i + 1);

      bool top = (plus < plus1 && plus1 > plus2 && minus > minus1)
                 || (plus < plus1 && minus > minus1 && minus1 < minus2);
      bool bottom = (minus < minus1 && minus1 > minus2 && plus > plus1)
                    || (minus < minus1 && plus > plus1 && plus1 < plus2);
      bool bearish = top && high[i] < high[i + 1] && rsi > rsi1 && adx < 25.0;
      bool bullish = bottom && low[i] > low[i + 1] && rsi < rsi1 && adx < 25.0;

      if(bullish) BuyBuffer[i] = low[i] - ArrowGapPoints * Point;
      if(bearish) SellBuffer[i] = high[i] + ArrowGapPoints * Point;
   }
   return rates_total;
}
