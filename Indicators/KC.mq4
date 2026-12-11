#property strict
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_color1 Green
#property indicator_color2 Green
#property indicator_color3 Green
#property indicator_color4 Red
#property indicator_color5 LimeGreen

input int                ChannelPeriod = 20;
input double             ChannelShift = 2.5;
input ENUM_MA_METHOD     SmoothingMethod = MODE_EMA;
input ENUM_APPLIED_PRICE StochasticPrice = PRICE_CLOSE;
input int                KPeriod = 5;
input int                KSmoothing = 3;
input int                DPeriod = 3;
input bool               ShowUpper = true;
input bool               ShowMiddle = true;
input bool               ShowLower = true;
input color              ChannelColor = clrMediumSeaGreen;
input int                ArrowGapPoints = 10;

double UpperBuffer[];
double MiddleBuffer[];
double LowerBuffer[];
double SellBuffer[];
double BuyBuffer[];
double RawStochastic[];
double SmoothK[];

double GetAppliedPrice(const int shift, const ENUM_APPLIED_PRICE price,
                       const double &open[], const double &high[],
                       const double &low[], const double &close[])
{
   switch(price)
   {
      case PRICE_OPEN:     return open[shift];
      case PRICE_HIGH:     return high[shift];
      case PRICE_LOW:      return low[shift];
      case PRICE_MEDIAN:   return (high[shift] + low[shift]) * 0.5;
      case PRICE_TYPICAL:  return (high[shift] + low[shift] + close[shift]) / 3.0;
      case PRICE_WEIGHTED: return (high[shift] + low[shift] + 2.0 * close[shift]) / 4.0;
      default:             return close[shift];
   }
}

int OnInit()
{
   IndicatorShortName("KC");
   SetIndexBuffer(0, UpperBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, MiddleBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, LowerBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, SellBuffer, INDICATOR_DATA);
   SetIndexBuffer(4, BuyBuffer, INDICATOR_DATA);
   ArraySetAsSeries(UpperBuffer, true);
   ArraySetAsSeries(MiddleBuffer, true);
   ArraySetAsSeries(LowerBuffer, true);
   ArraySetAsSeries(SellBuffer, true);
   ArraySetAsSeries(BuyBuffer, true);
   ArraySetAsSeries(RawStochastic, true);
   ArraySetAsSeries(SmoothK, true);
   SetIndexStyle(0, ShowUpper ? DRAW_LINE : DRAW_NONE, STYLE_SOLID, 1, ChannelColor);
   SetIndexLabel(0, "Upper Band");
   SetIndexStyle(1, ShowMiddle ? DRAW_LINE : DRAW_NONE, STYLE_SOLID, 1, ChannelColor);
   SetIndexLabel(1, "Middle");
   SetIndexStyle(2, ShowLower ? DRAW_LINE : DRAW_NONE, STYLE_SOLID, 1, ChannelColor);
   SetIndexLabel(2, "Lower Band");
   SetIndexStyle(3, DRAW_ARROW, STYLE_SOLID, 1, clrRed);
   SetIndexArrow(3, 234);
   SetIndexLabel(3, "Short Signal");
   SetIndexEmptyValue(3, EMPTY_VALUE);
   SetIndexStyle(4, DRAW_ARROW, STYLE_SOLID, 1, clrLimeGreen);
   SetIndexArrow(4, 233);
   SetIndexLabel(4, "Long Signal");
   SetIndexEmptyValue(4, EMPTY_VALUE);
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
   if(rates_total < ChannelPeriod || rates_total < KPeriod + KSmoothing + DPeriod)
      return 0;
   ArrayResize(RawStochastic, rates_total);
   ArrayResize(SmoothK, rates_total);
   for(int i = rates_total - 1; i >= 0; --i)
   {
      if(i + KPeriod - 1 >= rates_total)
      {
         RawStochastic[i] = 0.0;
         SmoothK[i] = 0.0;
         continue;
      }
      int lowIndex = iLowest(NULL, 0, MODE_LOW, KPeriod, i);
      int highIndex = iHighest(NULL, 0, MODE_HIGH, KPeriod, i);
      double range = high[highIndex] - low[lowIndex];
      RawStochastic[i] = (range != 0.0)
                         ? (GetAppliedPrice(i, StochasticPrice, open, high, low, close)
                            - low[lowIndex]) / range * 100.0
                         : 0.0;
   }
   for(int i = rates_total - 1; i >= 0; --i)
   {
      SmoothK[i] = iMAOnArray(RawStochastic, rates_total, KSmoothing, 0, MODE_SMA, i);
   }

   int limit = (prev_calculated > 0) ? rates_total - prev_calculated + 1 : rates_total - 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      double middle = iMA(NULL, 0, ChannelPeriod, 0, SmoothingMethod, PRICE_TYPICAL, i);
      double atr = iATR(NULL, 0, ChannelPeriod, i);
      double upper = middle + atr * ChannelShift;
      double lower = middle - atr * ChannelShift;
      double k = SmoothK[i];
      double d = iMAOnArray(SmoothK, rates_total, DPeriod, 0, MODE_SMA, i);

      UpperBuffer[i] = upper;
      MiddleBuffer[i] = middle;
      LowerBuffer[i] = lower;
      SellBuffer[i] = EMPTY_VALUE;
      BuyBuffer[i] = EMPTY_VALUE;
      if(i + KPeriod + KSmoothing + DPeriod >= rates_total) continue;
      if(k >= 90.0 && d >= 90.0 && upper <= close[i])
         SellBuffer[i] = high[i] + ArrowGapPoints * Point;
      if(k <= 10.0 && d <= 10.0 && lower >= close[i])
         BuyBuffer[i] = low[i] - ArrowGapPoints * Point;
   }
   return rates_total;
}
