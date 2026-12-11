#property strict
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_minimum 0
#property indicator_maximum 100
#property indicator_level1 32
#property indicator_level2 50
#property indicator_level3 68
#property indicator_color1 DodgerBlue
#property indicator_color2 DodgerBlue
#property indicator_color3 Orange
#property indicator_color4 LimeGreen
#property indicator_color5 Magenta

input int RsiPeriod = 13;
input int BandLength = 34;
input int FastLength = 2;
input int SlowLength = 7;

double UpperBand[];
double LowerBand[];
double MiddleBand[];
double SlowAverage[];
double FastAverage[];

int OnInit()
{
   SetIndexBuffer(0, UpperBand);
   SetIndexBuffer(1, LowerBand);
   SetIndexBuffer(2, MiddleBand);
   SetIndexBuffer(3, SlowAverage);
   SetIndexBuffer(4, FastAverage);
   ArraySetAsSeries(UpperBand, true);
   ArraySetAsSeries(LowerBand, true);
   ArraySetAsSeries(MiddleBand, true);
   ArraySetAsSeries(SlowAverage, true);
   ArraySetAsSeries(FastAverage, true);
   for(int n = 0; n < 5; ++n) SetIndexStyle(n, DRAW_LINE, STYLE_SOLID, 1);
   SetIndexLabel(0, "Upper Band");
   SetIndexLabel(1, "Lower Band");
   SetIndexLabel(2, "Middle Band");
   SetIndexLabel(3, "Slow MA");
   SetIndexLabel(4, "Fast MA");
   IndicatorShortName("Traders Dynamic Index");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < MathMax(BandLength, RsiPeriod) + 2) return(0);
   ArraySetAsSeries(close, true);
   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated + 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      if(i + MathMax(BandLength, SlowLength) > rates_total ||
         i + MathMax(FastLength, RsiPeriod) > rates_total)
      {
         UpperBand[i] = EMPTY_VALUE;
         LowerBand[i] = EMPTY_VALUE;
         MiddleBand[i] = EMPTY_VALUE;
         FastAverage[i] = EMPTY_VALUE;
         SlowAverage[i] = EMPTY_VALUE;
         continue;
      }
      double sum = 0.0, sumFast = 0.0, sumSlow = 0.0;
      double vals[];
      ArrayResize(vals, BandLength);
      for(int j = 0; j < BandLength; ++j)
      {
         vals[j] = iRSI(NULL, 0, RsiPeriod, PRICE_CLOSE, i + j);
         sum += vals[j];
      }
      for(int k = 0; k < FastLength; ++k)
         sumFast += iRSI(NULL, 0, RsiPeriod, PRICE_CLOSE, i + k);
      for(int m = 0; m < SlowLength; ++m)
         sumSlow += iRSI(NULL, 0, RsiPeriod, PRICE_CLOSE, i + m);
      double mean = sum / BandLength;
      double variance = 0.0;
      for(int q = 0; q < BandLength; ++q)
         variance += (vals[q] - mean) * (vals[q] - mean);
      double deviation = MathSqrt(variance / BandLength) * 1.6185;
      UpperBand[i] = mean + deviation;
      LowerBand[i] = mean - deviation;
      MiddleBand[i] = mean;
      FastAverage[i] = sumFast / FastLength;
      SlowAverage[i] = sumSlow / SlowLength;
   }
   return(rates_total);
}
