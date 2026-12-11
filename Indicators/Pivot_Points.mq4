#property strict
#property indicator_chart_window
#property indicator_buffers 7
#property indicator_color1 Red
#property indicator_color2 LimeGreen
#property indicator_color3 DodgerBlue
#property indicator_color4 Gold
#property indicator_color5 LimeGreen
#property indicator_color6 DodgerBlue
#property indicator_color7 Gold

enum PivotMethod
{
   Classic = 0,
   Fibonacci = 1,
   Camarilla = 2,
   Woodie = 3,
   DeMark = 4
};
input PivotMethod Method = Classic;

double Pivot[], R1[], R2[], R3[], S1[], S2[], S3[];
void SetEmpty(const int i);

int OnInit()
{
   SetIndexBuffer(0, Pivot);
   SetIndexBuffer(1, R1);
   SetIndexBuffer(2, R2);
   SetIndexBuffer(3, R3);
   SetIndexBuffer(4, S1);
   SetIndexBuffer(5, S2);
   SetIndexBuffer(6, S3);
   for(int i = 0; i < 7; ++i)
   {
      SetIndexStyle(i, DRAW_LINE, STYLE_DOT, 1);
      SetIndexEmptyValue(i, EMPTY_VALUE);
   }
   ArraySetAsSeries(Pivot, true);
   ArraySetAsSeries(R1, true);
   ArraySetAsSeries(R2, true);
   ArraySetAsSeries(R3, true);
   ArraySetAsSeries(S1, true);
   ArraySetAsSeries(S2, true);
   ArraySetAsSeries(S3, true);
   SetIndexLabel(0, "Pivot");
   SetIndexLabel(1, "R1");
   SetIndexLabel(2, "R2");
   SetIndexLabel(3, "R3");
   SetIndexLabel(4, "S1");
   SetIndexLabel(5, "S2");
   SetIndexLabel(6, "S3");
   IndicatorShortName("Pivot Points");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < 2) return(0);
   ArraySetAsSeries(time, true);
   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated + 1;
   if(limit > rates_total - 1) limit = rates_total - 1;
   for(int i = limit; i >= 0; --i)
   {
      int tf = PERIOD_W1;
      if(Period() == PERIOD_D1) tf = PERIOD_MN1;
      else if(Period() == PERIOD_W1 || Period() == PERIOD_MN1) tf = PERIOD_MN1;
      int shift = iBarShift(NULL, tf, time[i], false);
      if(shift < 0) { SetEmpty(i); continue; }
      int sourceShift = shift + 1;
      double h = iHigh(NULL, tf, sourceShift);
      double l = iLow(NULL, tf, sourceShift);
      double c = iClose(NULL, tf, sourceShift);
      if(h <= 0 || l <= 0 || c <= 0) { SetEmpty(i); continue; }
      double p = 0, r1 = EMPTY_VALUE, r2 = EMPTY_VALUE, r3 = EMPTY_VALUE;
      double s1 = EMPTY_VALUE, s2 = EMPTY_VALUE, s3 = EMPTY_VALUE;
      double range = h - l;
      if(Method == Classic)
      {
         p = (h + l + c) / 3.0;
         r1 = 2*p-l; r2 = p+range; r3 = h+2*(p-l);
         s1 = 2*p-h; s2 = p-range; s3 = l-2*(h-p);
      }
      else if(Method == Fibonacci)
      {
         p = (h + l + c) / 3.0;
         r1 = p+range*0.382; r2 = p+range*0.618; r3 = p+range;
         s1 = p-range*0.382; s2 = p-range*0.618; s3 = p-range;
      }
      else if(Method == Camarilla)
      {
         p = (h + l + c) / 3.0;
         r1 = p+range*1.1/12; r2 = p+range*1.1/6; r3 = p+range*1.1/4;
         s1 = p-range*1.1/12; s2 = p-range*1.1/6; s3 = p-range*1.1/4;
      }
      else if(Method == Woodie)
      {
         p = (h + l + 2*c) / 4.0;
         r1 = 2*p-l; r2 = p+range;
         s1 = 2*p-h; s2 = p-range;
      }
      else
      {
         double x = h + 2*l + c;
         p = x/4.0; r1 = x/2.0-l; s1 = x/2.0-h;
      }
      Pivot[i]=p; R1[i]=r1; R2[i]=r2; R3[i]=r3;
      S1[i]=s1; S2[i]=s2; S3[i]=s3;
   }
   return(rates_total);
}

void SetEmpty(const int i)
{
   Pivot[i]=EMPTY_VALUE; R1[i]=EMPTY_VALUE; R2[i]=EMPTY_VALUE; R3[i]=EMPTY_VALUE;
   S1[i]=EMPTY_VALUE; S2[i]=EMPTY_VALUE; S3[i]=EMPTY_VALUE;
}
