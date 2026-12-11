#property strict
#property indicator_chart_window
#property indicator_buffers 5

input int                MAPeriod       = 50;
input ENUM_MA_METHOD     MAMethod       = MODE_EMA;
input int                ATRPeriod      = 14;
input double             ATRStopMultiple = 2.0;
input double             ArrowOffsetATR  = 0.2;

double MABuffer[];
double BuyArrowBuffer[];
double SellArrowBuffer[];
double BuyStopBuffer[];
double SellStopBuffer[];

int OnInit()
{
   if(MAPeriod < 1 || ATRPeriod < 1 || ATRStopMultiple <= 0.0 || ArrowOffsetATR < 0.0)
      return(INIT_PARAMETERS_INCORRECT);

   IndicatorShortName("MA + ATR Live Signals");

   SetIndexBuffer(0, MABuffer);
   SetIndexBuffer(1, BuyArrowBuffer);
   SetIndexBuffer(2, SellArrowBuffer);
   SetIndexBuffer(3, BuyStopBuffer);
   SetIndexBuffer(4, SellStopBuffer);

   ArraySetAsSeries(MABuffer, true);
   ArraySetAsSeries(BuyArrowBuffer, true);
   ArraySetAsSeries(SellArrowBuffer, true);
   ArraySetAsSeries(BuyStopBuffer, true);
   ArraySetAsSeries(SellStopBuffer, true);

   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 2, clrDodgerBlue);
   SetIndexLabel(0, "Moving Average");

   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 1, clrLimeGreen);
   SetIndexArrow(1, 233);
   SetIndexLabel(1, "Buy");

   SetIndexStyle(2, DRAW_ARROW, STYLE_SOLID, 1, clrTomato);
   SetIndexArrow(2, 234);
   SetIndexLabel(2, "Sell");

   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 2, clrLimeGreen);
   SetIndexArrow(3, 159);
   SetIndexLabel(3, "Buy ATR Stop");

   SetIndexStyle(4, DRAW_ARROW, STYLE_SOLID, 2, clrTomato);
   SetIndexArrow(4, 159);
   SetIndexLabel(4, "Sell ATR Stop");

   for(int index = 0; index < 5; index++)
      SetIndexEmptyValue(index, EMPTY_VALUE);

   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 2)
      return(0);

   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);

   for(int i = rates_total - 1; i >= 0; i--)
   {
      MABuffer[i] = iMA(NULL, 0, MAPeriod, 0, MAMethod, PRICE_CLOSE, i);
      BuyArrowBuffer[i] = EMPTY_VALUE;
      SellArrowBuffer[i] = EMPTY_VALUE;
      BuyStopBuffer[i] = EMPTY_VALUE;
      SellStopBuffer[i] = EMPTY_VALUE;
   }

   for(int i = rates_total - 2; i >= 0; i--)
   {
      double atr = iATR(NULL, 0, ATRPeriod, i);
      if(atr <= 0.0)
         continue;

      bool crossedUp = close[i] > MABuffer[i] && close[i + 1] <= MABuffer[i + 1];
      bool crossedDown = close[i] < MABuffer[i] && close[i + 1] >= MABuffer[i + 1];
      double arrowOffset = atr * ArrowOffsetATR;

      if(crossedUp)
      {
         BuyArrowBuffer[i] = low[i] - arrowOffset;
         BuyStopBuffer[i] = close[i] - atr * ATRStopMultiple;
      }
      else if(crossedDown)
      {
         SellArrowBuffer[i] = high[i] + arrowOffset;
         SellStopBuffer[i] = close[i] + atr * ATRStopMultiple;
      }
   }

   return(rates_total);
}
