#property strict
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_color1 LimeGreen
#property indicator_color2 Gold
#property indicator_color3 Tomato
#property indicator_color4 LimeGreen
#property indicator_color5 Tomato

input int EmaFastPeriod = 20;
input int EmaMiddlePeriod = 50;
input int EmaSlowPeriod = 200;
input bool FollowEma200 = false;
input bool ShowEma50Cross200 = false;

double EmaFast[];
double EmaMiddle[];
double EmaSlow[];
double BuySignal[];
double SellSignal[];

int OnInit()
{
   SetIndexBuffer(0, EmaFast);
   SetIndexBuffer(1, EmaMiddle);
   SetIndexBuffer(2, EmaSlow);
   SetIndexBuffer(3, BuySignal);
   SetIndexBuffer(4, SellSignal);
   ArraySetAsSeries(EmaFast, true);
   ArraySetAsSeries(EmaMiddle, true);
   ArraySetAsSeries(EmaSlow, true);
   ArraySetAsSeries(BuySignal, true);
   ArraySetAsSeries(SellSignal, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 1);
   SetIndexArrow(3, 241);
   SetIndexStyle(4, DRAW_ARROW, STYLE_SOLID, 1);
   SetIndexArrow(4, 242);
   SetIndexLabel(0, "EMA 20");
   SetIndexLabel(1, "EMA 50");
   SetIndexLabel(2, "EMA 200");
   SetIndexLabel(3, "BUY");
   SetIndexLabel(4, "SELL");
   IndicatorShortName("EMA 20/50/200 by Suman");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < EmaSlowPeriod + 2)
      return(0);
   ArraySetAsSeries(time, true);
   ArraySetAsSeries(close, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated + 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      EmaFast[i] = iMA(NULL, 0, EmaFastPeriod, 0, MODE_EMA, PRICE_CLOSE, i);
      EmaMiddle[i] = iMA(NULL, 0, EmaMiddlePeriod, 0, MODE_EMA, PRICE_CLOSE, i);
      EmaSlow[i] = iMA(NULL, 0, EmaSlowPeriod, 0, MODE_EMA, PRICE_CLOSE, i);
      BuySignal[i] = EMPTY_VALUE;
      SellSignal[i] = EMPTY_VALUE;
      if(i + 1 >= rates_total) continue;

      bool crossUp = EmaMiddle[i + 1] > EmaFast[i + 1] && EmaFast[i] > EmaMiddle[i];
      bool crossDown = EmaMiddle[i + 1] < EmaFast[i + 1] && EmaFast[i] < EmaMiddle[i];
      bool buy = FollowEma200 ? (crossUp && EmaSlow[i + 1] < EmaSlow[i]) : crossUp;
      bool sell = FollowEma200 ? (crossDown && EmaSlow[i + 1] > EmaSlow[i]) : crossDown;
      if(buy) BuySignal[i] = low[i] - 2 * _Point;
      if(sell) SellSignal[i] = high[i] + 2 * _Point;

      if(ShowEma50Cross200)
      {
         if(EmaSlow[i + 1] > EmaMiddle[i + 1] && EmaMiddle[i] > EmaSlow[i])
            BuySignal[i] = low[i] - 4 * _Point;
         if(EmaSlow[i + 1] < EmaMiddle[i + 1] && EmaMiddle[i] < EmaSlow[i])
            SellSignal[i] = high[i] + 4 * _Point;
      }
   }
   return(rates_total);
}
