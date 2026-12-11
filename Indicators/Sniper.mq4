#property strict
#property indicator_chart_window
#property indicator_buffers 10
#property indicator_color1 LimeGreen
#property indicator_color2 Tomato
#property indicator_color3 Black
#property indicator_color4 Red
#property indicator_color5 LimeGreen
#property indicator_color6 LimeGreen
#property indicator_color7 Tomato
#property indicator_color8 LimeGreen
#property indicator_color9 Tomato
#property indicator_color10 Silver

#include "MrManiCore.mqh"

input int SupportResistanceLength = 6;
input int Ema1Period = 13;
input int Ema2Period = 21;
input bool ShowHullMA = true;
input int HullBaseLength = 8;
input int HullLengthScalar = 5;

double Ema1[], Ema2[], Hull[], Resistance[], Support[];
double Buy[], Sell[], SupertrendBuy[], SupertrendSell[], HiddenState[];
double FinalUp[], FinalDown[];

int OnInit()
{
   SetIndexBuffer(0, Ema1); SetIndexBuffer(1, Ema2); SetIndexBuffer(2, Hull);
   SetIndexBuffer(3, Resistance); SetIndexBuffer(4, Support);
   SetIndexBuffer(5, Buy); SetIndexBuffer(6, Sell);
   SetIndexBuffer(7, SupertrendBuy); SetIndexBuffer(8, SupertrendSell);
   SetIndexBuffer(9, HiddenState);
   ArraySetAsSeries(Ema1, true); ArraySetAsSeries(Ema2, true); ArraySetAsSeries(Hull, true);
   ArraySetAsSeries(Resistance, true); ArraySetAsSeries(Support, true);
   ArraySetAsSeries(Buy, true); ArraySetAsSeries(Sell, true);
   ArraySetAsSeries(SupertrendBuy, true); ArraySetAsSeries(SupertrendSell, true);
   ArraySetAsSeries(HiddenState, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 1); SetIndexLabel(0, "EMA 13");
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 1); SetIndexLabel(1, "EMA 21");
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, 2); SetIndexLabel(2, "Hull MA");
   SetIndexStyle(3, DRAW_LINE, STYLE_SOLID, 1); SetIndexLabel(3, "Resistance");
   SetIndexStyle(4, DRAW_LINE, STYLE_SOLID, 1); SetIndexLabel(4, "Support");
   SetIndexStyle(5, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(5, 241); SetIndexLabel(5, "BUY");
   SetIndexStyle(6, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(6, 242); SetIndexLabel(6, "SELL");
   SetIndexStyle(7, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(7, 233); SetIndexLabel(7, "Supertrend Up");
   SetIndexStyle(8, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(8, 234); SetIndexLabel(8, "Supertrend Down");
   SetIndexStyle(9, DRAW_NONE);
   IndicatorShortName("Vdub FX SniperVX2 (MQL4 port)");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < 50) return(0);
   ArraySetAsSeries(time, true); ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true); ArraySetAsSeries(close, true);
   ArrayResize(FinalUp, rates_total);
   ArrayResize(FinalDown, rates_total);
   ArraySetAsSeries(FinalUp, true);
   ArraySetAsSeries(FinalDown, true);

   FillMrMani(rates_total, high, low, close, Ema1, Ema2, Hull, Buy, Sell);
   int hullPeriod = MathMax(1, HullBaseLength + HullLengthScalar * 6);
   for(int i = rates_total - 1; i >= 0; --i)
   {
      Ema1[i] = iMA(NULL, 0, Ema1Period, 0, MODE_EMA, PRICE_CLOSE, i);
      Ema2[i] = iMA(NULL, 0, Ema2Period, 0, MODE_EMA, PRICE_CLOSE, i);
      Hull[i] = ShowHullMA ? MrManiHull(close, i, hullPeriod, rates_total) : EMPTY_VALUE;
      Buy[i] = EMPTY_VALUE; Sell[i] = EMPTY_VALUE;
      SupertrendBuy[i] = EMPTY_VALUE; SupertrendSell[i] = EMPTY_VALUE;
      HiddenState[i] = 0.0;

      double highestClose = -1.0e100, lowestClose = 1.0e100;
      double highestHigh = -1.0e100, lowestLow = 1.0e100;
      for(int k = 0; k < 13 && i + k < rates_total; ++k)
      {
         highestClose = MathMax(highestClose, close[i + k]);
         lowestClose = MathMin(lowestClose, close[i + k]);
      }
      for(int k = 0; k < SupportResistanceLength && i + k < rates_total; ++k)
      {
         highestHigh = MathMax(highestHigh, high[i + k]);
         lowestLow = MathMin(lowestLow, low[i + k]);
      }
      Resistance[i] = (high[i] >= highestHigh) ? high[i] :
         ((i + 1 < rates_total) ? Resistance[i + 1] : highestClose);
      Support[i] = (low[i] <= lowestLow) ? low[i] :
         ((i + 1 < rates_total) ? Support[i + 1] : lowestClose);

      double tr = high[i] - low[i];
      if(i + 1 < rates_total)
         tr = MathMax(tr, MathMax(MathAbs(high[i] - close[i + 1]),
                                  MathAbs(low[i] - close[i + 1])));
      double mid = (high[i] + low[i]) / 2.0;
      double baseUp = mid - 3.0 * tr;
      double baseDown = mid + 3.0 * tr;
      double priorUp = (i + 1 < rates_total) ? FinalUp[i + 1] : baseUp;
      double priorDown = (i + 1 < rates_total) ? FinalDown[i + 1] : baseDown;
      FinalUp[i] = (i + 1 < rates_total && close[i + 1] > priorUp) ?
         MathMax(baseUp, priorUp) : baseUp;
      FinalDown[i] = (i + 1 < rates_total && close[i + 1] < priorDown) ?
         MathMin(baseDown, priorDown) : baseDown;
      double oldState = (i + 1 < rates_total) ? HiddenState[i + 1] : 0.0;
      double state = oldState;
      if(i + 1 < rates_total && close[i] > priorDown) state = 1.0;
      else if(i + 1 < rates_total && close[i] < priorUp) state = -1.0;
      HiddenState[i] = state;
      if(i + 1 < rates_total && state == 1.0 && oldState == -1.0)
         SupertrendBuy[i] = low[i] - 3.0 * _Point;
      if(i + 1 < rates_total && state == -1.0 && oldState == 1.0)
         SupertrendSell[i] = high[i] + 3.0 * _Point;

      if(i + 2 < rates_total)
      {
         bool rising = Ema1[i] > Ema1[i + 1] && Ema1[i + 1] > Ema1[i + 2];
         bool falling = Ema1[i] < Ema1[i + 1] && Ema1[i + 1] < Ema1[i + 2];
         if(Buy[i] != EMPTY_VALUE && !rising) Buy[i] = EMPTY_VALUE;
         if(Sell[i] != EMPTY_VALUE && !falling) Sell[i] = EMPTY_VALUE;
      }
   }
   return(rates_total);
}
