#property strict
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_color1 LimeGreen
#property indicator_color2 SteelBlue
#property indicator_color3 Magenta
#property indicator_color4 LimeGreen
#property indicator_color5 Tomato

#include "MrManiCore.mqh"

double Ema13[], Ema21[], Hull[], Buy[], Sell[];

int OnInit()
{
   SetIndexBuffer(0, Ema13);
   SetIndexBuffer(1, Ema21);
   SetIndexBuffer(2, Hull);
   SetIndexBuffer(3, Buy);
   SetIndexBuffer(4, Sell);
   ArraySetAsSeries(Ema13, true); ArraySetAsSeries(Ema21, true);
   ArraySetAsSeries(Hull, true); ArraySetAsSeries(Buy, true); ArraySetAsSeries(Sell, true);
   SetIndexStyle(0, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(1, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, 2);
   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(3, 241);
   SetIndexStyle(4, DRAW_ARROW, STYLE_SOLID, 1); SetIndexArrow(4, 242);
   SetIndexLabel(0, "EMA 13"); SetIndexLabel(1, "EMA 21");
   SetIndexLabel(2, "HMA 30"); SetIndexLabel(3, "BUY"); SetIndexLabel(4, "SELL");
   IndicatorShortName("Vdubs Mr Mani");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < 40) return(0);
   ArraySetAsSeries(high, true); ArraySetAsSeries(low, true); ArraySetAsSeries(close, true);
   FillMrMani(rates_total, high, low, close, Ema13, Ema21, Hull, Buy, Sell);
   return(rates_total);
}
