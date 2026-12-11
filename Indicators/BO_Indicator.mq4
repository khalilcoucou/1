#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1 Green
#property indicator_color2 Red

input int                BBPeriod = 20;
input int                BBDeviations = 1;
input ENUM_MA_METHOD     AverageMethod = MODE_SMA;
input ENUM_APPLIED_PRICE BBPrice = PRICE_CLOSE;
input ENUM_APPLIED_PRICE RSIPrice = PRICE_CLOSE;
input int                ArrowGapPoints = 10;

double BuyBuffer[];
double SellBuffer[];
double GainSeries[];
double LossSeries[];

double AppliedValue(const int shift, const ENUM_APPLIED_PRICE price,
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
   IndicatorShortName("BO Indicator");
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
   ArraySetAsSeries(open, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);
   if(rates_total < MathMax(BBPeriod, 21) + 2)
      return 0;

   ArrayResize(GainSeries, rates_total);
   ArrayResize(LossSeries, rates_total);
   ArraySetAsSeries(GainSeries, true);
   ArraySetAsSeries(LossSeries, true);
   for(int i = rates_total - 1; i >= 0; --i)
   {
      double delta = (i + 1 < rates_total)
                     ? AppliedValue(i, RSIPrice, open, high, low, close)
                       - AppliedValue(i + 1, RSIPrice, open, high, low, close)
                     : 0.0;
      GainSeries[i] = MathMax(delta, 0.0);
      LossSeries[i] = MathMax(-delta, 0.0);
   }

   int limit = (prev_calculated > 0) ? rates_total - prev_calculated + 1 : rates_total;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      BuyBuffer[i] = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;
      if(i + MathMax(BBPeriod, 21) >= rates_total || i + 1 >= rates_total)
         continue;

      double price = AppliedValue(i, BBPrice, open, high, low, close);
      double middle = iMA(NULL, 0, BBPeriod, 0, AverageMethod, BBPrice, i);
      double deviation = iStdDev(NULL, 0, BBPeriod, 0, AverageMethod, BBPrice, i);
      double upper = middle + BBDeviations * deviation;
      double lower = middle - BBDeviations * deviation;
      double bbr = (upper != lower) ? (price - lower) / (upper - lower) : 0.0;

      double gain = iMAOnArray(GainSeries, rates_total, BBPeriod, 0, AverageMethod, i);
      double loss = iMAOnArray(LossSeries, rates_total, BBPeriod, 0, AverageMethod, i);
      double rsi = (loss > 0.0) ? 100.0 - 100.0 / (1.0 + gain / loss)
                                : (gain > 0.0 ? 100.0 : 0.0);
      double cci = iCCI(NULL, 0, 20, PRICE_TYPICAL, i);
      double fastEma = iMA(NULL, 0, 9, 0, MODE_EMA, PRICE_CLOSE, i + 1);
      bool previousAbove = open[i + 1] > fastEma && close[i + 1] > fastEma;
      bool previousBelow = open[i + 1] < fastEma && close[i + 1] < fastEma;

      if(cci > 100.0 && rsi > 70.0 && bbr > 1.0 && previousAbove)
         BuyBuffer[i] = low[i] - ArrowGapPoints * Point;
      if(cci < -100.0 && rsi < 30.0 && bbr < 0.0 && previousBelow)
         SellBuffer[i] = high[i] + ArrowGapPoints * Point;
   }
   return rates_total;
}
