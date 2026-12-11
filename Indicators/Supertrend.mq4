#property strict
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_color1 LimeGreen
#property indicator_color2 Tomato
#property indicator_color3 Silver

input int AtrPeriod = 7;
input double AtrMultiplier = 3.0;

double UpTrend[];
double DownTrend[];
double TrendState[];
double FinalUp[];
double FinalDown[];

int OnInit()
{
   SetIndexBuffer(0, UpTrend);
   SetIndexBuffer(1, DownTrend);
   SetIndexBuffer(2, TrendState);
   SetIndexBuffer(3, FinalUp);
   SetIndexBuffer(4, FinalDown);
   ArraySetAsSeries(UpTrend, true);
   ArraySetAsSeries(DownTrend, true);
   ArraySetAsSeries(TrendState, true);
   ArraySetAsSeries(FinalUp, true);
   ArraySetAsSeries(FinalDown, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(2, DRAW_NONE);
   SetIndexStyle(3, DRAW_NONE);
   SetIndexStyle(4, DRAW_NONE);
   SetIndexLabel(0, "Supertrend Up");
   SetIndexLabel(1, "Supertrend Down");
   IndicatorShortName("Supertrend (" + IntegerToString(AtrPeriod) + "," +
                       DoubleToString(AtrMultiplier, 2) + ")");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < AtrPeriod + 3) return(0);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);
   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated + 2;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      double atr = iATR(NULL, 0, AtrPeriod, i);
      double basicUp = (high[i] + low[i]) / 2.0 - AtrMultiplier * atr;
      double basicDown = (high[i] + low[i]) / 2.0 + AtrMultiplier * atr;
      double prevUp = (i + 1 < rates_total) ? FinalUp[i + 1] : basicUp;
      double prevDown = (i + 1 < rates_total) ? FinalDown[i + 1] : basicDown;
      double up = (i + 1 < rates_total && close[i + 1] > prevUp) ? MathMax(basicUp, prevUp) : basicUp;
      double down = (i + 1 < rates_total && close[i + 1] < prevDown) ? MathMin(basicDown, prevDown) : basicDown;
      FinalUp[i] = up;
      FinalDown[i] = down;
      double previousState = (i + 1 < rates_total) ? TrendState[i + 1] : 1.0;
      double state = previousState;
      if(i + 1 < rates_total && close[i] > prevDown) state = 1.0;
      else if(i + 1 < rates_total && close[i] < prevUp) state = -1.0;
      TrendState[i] = state;
      UpTrend[i] = (state > 0) ? up : EMPTY_VALUE;
      DownTrend[i] = (state < 0) ? down : EMPTY_VALUE;
   }
   return(rates_total);
}
