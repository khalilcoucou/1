#property strict
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_color1 Blue
#property indicator_color2 Red
#property indicator_color3 Blue
#property indicator_color4 Red

input int    BBPeriod = 21;
input double BBDeviations = 1.0;
input bool   UseATRFilter = true;
input int    ATRPeriod = 5;
input bool   HideLabels = false;

double UpTrendBuffer[];
double DownTrendBuffer[];
double BuyBuffer[];
double SellBuffer[];
double TrendState[];
int DirectionState[];

int OnInit()
{
   IndicatorShortName("Follow Line Indicator");
   SetIndexBuffer(0, UpTrendBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, DownTrendBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, BuyBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, SellBuffer, INDICATOR_DATA);
   ArraySetAsSeries(UpTrendBuffer, true);
   ArraySetAsSeries(DownTrendBuffer, true);
   ArraySetAsSeries(BuyBuffer, true);
   ArraySetAsSeries(SellBuffer, true);
   ArraySetAsSeries(TrendState, true);
   ArraySetAsSeries(DirectionState, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 2, clrBlue);
   SetIndexLabel(0, "Trend Line Up");
   SetIndexEmptyValue(0, EMPTY_VALUE);
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 2, clrRed);
   SetIndexLabel(1, "Trend Line Down");
   SetIndexEmptyValue(1, EMPTY_VALUE);
   SetIndexStyle(2, DRAW_ARROW, STYLE_SOLID, 1, clrBlue);
   SetIndexArrow(2, 233);
   SetIndexLabel(2, "Buy");
   SetIndexEmptyValue(2, EMPTY_VALUE);
   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 1, clrRed);
   SetIndexArrow(3, 234);
   SetIndexLabel(3, "Sell");
   SetIndexEmptyValue(3, EMPTY_VALUE);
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
   if(rates_total < BBPeriod + 2) return 0;
   ArrayResize(TrendState, rates_total);
   ArrayResize(DirectionState, rates_total);
   ArraySetAsSeries(TrendState, true);
   ArraySetAsSeries(DirectionState, true);
   for(int i = rates_total - 1; i >= 0; --i)
   {
      double priorTrend = (i + 1 < rates_total) ? TrendState[i + 1] : 0.0;
      int priorDirection = (i + 1 < rates_total) ? DirectionState[i + 1] : 0;
      double middle = iMA(NULL, 0, BBPeriod, 0, MODE_SMA, PRICE_CLOSE, i);
      double deviation = iStdDev(NULL, 0, BBPeriod, 0, MODE_SMA, PRICE_CLOSE, i);
      double upper = middle + deviation * BBDeviations;
      double lower = middle - deviation * BBDeviations;
      int bbSignal = (close[i] > upper) ? 1 : ((close[i] < lower) ? -1 : 0);

      double trend = priorTrend;
      if(bbSignal > 0)
      {
         trend = low[i] - (UseATRFilter ? iATR(NULL, 0, ATRPeriod, i) : 0.0);
         if(trend < priorTrend) trend = priorTrend;
      }
      else if(bbSignal < 0)
      {
         trend = high[i] + (UseATRFilter ? iATR(NULL, 0, ATRPeriod, i) : 0.0);
         if(trend > priorTrend) trend = priorTrend;
      }

      int direction = priorDirection;
      if(trend > priorTrend) direction = 1;
      else if(trend < priorTrend) direction = -1;
      TrendState[i] = trend;
      DirectionState[i] = direction;
      BuyBuffer[i] = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;
      UpTrendBuffer[i] = (direction > 0) ? trend : EMPTY_VALUE;
      DownTrendBuffer[i] = (direction > 0) ? EMPTY_VALUE : trend;

      if(!HideLabels && i + 1 < rates_total)
      {
         if(priorDirection == -1 && direction == 1)
            BuyBuffer[i] = trend - iATR(NULL, 0, 8, i);
         if(priorDirection == 1 && direction == -1)
            SellBuffer[i] = trend + iATR(NULL, 0, 8, i);
      }
   }
   return rates_total;
}
