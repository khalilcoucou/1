#property strict
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_label1  "Keltner Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrMediumSeaGreen
#property indicator_label2  "Keltner Middle"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSeaGreen
#property indicator_label3  "Keltner Lower"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrMediumSeaGreen
#property indicator_label4  "Short"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_label5  "Long"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrLimeGreen

input int                InpPeriod       = 20;
input double             InpChannelShift = 3.0;
input ENUM_MA_METHOD     InpAverage      = MODE_EMA;
input int                InpKPeriod      = 5;
input int                InpKSmoothing   = 3;
input int                InpDPeriod      = 3;
input ENUM_APPLIED_PRICE InpStochSource  = PRICE_CLOSE;
input bool               InpShowUpper    = true;
input bool               InpShowMiddle   = true;
input bool               InpShowLower    = true;
input bool               InpShowSignals  = true;
input int                InpArrowGapPoints = 10;

double UpperBuffer[], MiddleBuffer[], LowerBuffer[], ShortBuffer[], LongBuffer[];

int OnInit()
{
   IndicatorBuffers(5);
   SetIndexBuffer(0, UpperBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, MiddleBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, LowerBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, ShortBuffer, INDICATOR_DATA);
   SetIndexBuffer(4, LongBuffer, INDICATOR_DATA);
   ArraySetAsSeries(UpperBuffer, true);
   ArraySetAsSeries(MiddleBuffer, true);
   ArraySetAsSeries(LowerBuffer, true);
   ArraySetAsSeries(ShortBuffer, true);
   ArraySetAsSeries(LongBuffer, true);
   SetIndexStyle(0, InpShowUpper ? DRAW_LINE : DRAW_NONE);
   SetIndexStyle(1, InpShowMiddle ? DRAW_LINE : DRAW_NONE);
   SetIndexStyle(2, InpShowLower ? DRAW_LINE : DRAW_NONE);
   SetIndexStyle(3, InpShowSignals ? DRAW_ARROW : DRAW_NONE);
   SetIndexStyle(4, InpShowSignals ? DRAW_ARROW : DRAW_NONE);
   SetIndexArrow(3, 234);
   SetIndexArrow(4, 233);
   SetIndexEmptyValue(3, EMPTY_VALUE);
   SetIndexEmptyValue(4, EMPTY_VALUE);
   IndicatorShortName("Keltner Channel & Stochastic");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(InpPeriod<1 || InpKPeriod<1 || InpKSmoothing<1 || InpDPeriod<1 ||
      rates_total < MathMax(InpPeriod, InpKPeriod + InpKSmoothing + InpDPeriod))
      return(0);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);
   ArraySetAsSeries(open, true);
   ArraySetAsSeries(UpperBuffer, true);
   ArraySetAsSeries(MiddleBuffer, true);
   ArraySetAsSeries(LowerBuffer, true);
   ArraySetAsSeries(ShortBuffer, true);
   ArraySetAsSeries(LongBuffer, true);

   for(int i = rates_total - 1; i >= 0; --i)
   {
      ShortBuffer[i] = EMPTY_VALUE;
      LongBuffer[i] = EMPTY_VALUE;
      if(i + InpPeriod > rates_total || i + InpKPeriod + InpKSmoothing + InpDPeriod - 2 > rates_total)
      {
         UpperBuffer[i] = MiddleBuffer[i] = LowerBuffer[i] = EMPTY_VALUE;
         continue;
      }
      double typical = (high[i] + low[i] + close[i]) / 3.0;
      double middle = iMA(NULL, 0, InpPeriod, 0, InpAverage, PRICE_TYPICAL, i);
      double atr = iATR(NULL, 0, InpPeriod, i);
      double upper = middle + atr * InpChannelShift;
      double lower = middle - atr * InpChannelShift;
      MiddleBuffer[i] = middle;
      UpperBuffer[i] = upper;
      LowerBuffer[i] = lower;
      if(!InpShowSignals)
         continue;

      double kSum = 0.0;
      bool valid = true;
      for(int ks = 0; ks < InpKSmoothing; ++ks)
      {
         int sh = i + ks;
         double hh = high[sh], ll = low[sh];
         for(int n = 1; n < InpKPeriod; ++n)
         {
            hh = MathMax(hh, high[sh + n]);
            ll = MathMin(ll, low[sh + n]);
         }
         double src = (InpStochSource == PRICE_OPEN ? open[sh] :
                       InpStochSource == PRICE_HIGH ? high[sh] :
                       InpStochSource == PRICE_LOW ? low[sh] :
                       InpStochSource == PRICE_MEDIAN ? (high[sh] + low[sh]) / 2.0 :
                       InpStochSource == PRICE_TYPICAL ? (high[sh] + low[sh] + close[sh]) / 3.0 :
                       InpStochSource == PRICE_WEIGHTED ? (high[sh] + low[sh] + 2.0 * close[sh]) / 4.0 : close[sh]);
         if(hh <= ll) { valid = false; break; }
         kSum += 100.0 * (src - ll) / (hh - ll);
      }
      if(!valid) continue;
      double k = kSum / InpKSmoothing;
      double dSum = k;
      for(int ds = 1; ds < InpDPeriod; ++ds)
      {
         double smoothedK = 0.0;
         for(int ks = 0; ks < InpKSmoothing; ++ks)
         {
            int sh = i + ds + ks;
            double hh = high[sh], ll = low[sh];
            for(int n = 1; n < InpKPeriod; ++n) { hh = MathMax(hh, high[sh+n]); ll = MathMin(ll, low[sh+n]); }
            double src = (InpStochSource == PRICE_OPEN ? open[sh] :
                          InpStochSource == PRICE_HIGH ? high[sh] :
                          InpStochSource == PRICE_LOW ? low[sh] :
                          InpStochSource == PRICE_MEDIAN ? (high[sh] + low[sh]) / 2.0 :
                          InpStochSource == PRICE_TYPICAL ? (high[sh] + low[sh] + close[sh]) / 3.0 :
                          InpStochSource == PRICE_WEIGHTED ? (high[sh] + low[sh] + 2.0 * close[sh]) / 4.0 : close[sh]);
            if(hh <= ll) { valid = false; break; }
            smoothedK += 100.0 * (src - ll) / (hh - ll);
         }
         if(!valid) break;
         dSum += smoothedK / InpKSmoothing;
      }
      if(!valid) continue;
      double d = dSum / InpDPeriod;
      double gap = MathMax((double)InpArrowGapPoints * _Point, atr * 0.05);
      if(k >= 80.0 && d >= 80.0 && d >= k && upper <= close[i])
         ShortBuffer[i] = high[i] + gap;
      if(k <= 20.0 && d <= 20.0 && k >= d && lower >= close[i])
         LongBuffer[i] = low[i] - gap;
   }
   return(rates_total);
}
