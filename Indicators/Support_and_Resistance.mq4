#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_label1  "Resistance"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_label2  "Support"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGreen

input int InpLookback=21;
input color InpResistanceColor=clrRed;
input color InpSupportColor=clrGreen;
double ResistanceBuffer[],SupportBuffer[];

int OnInit()
{
   IndicatorBuffers(2);
   SetIndexBuffer(0,ResistanceBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SupportBuffer,INDICATOR_DATA);
   ArraySetAsSeries(ResistanceBuffer,true); ArraySetAsSeries(SupportBuffer,true);
   SetIndexStyle(0,DRAW_LINE,STYLE_SOLID,2,InpResistanceColor);
   SetIndexStyle(1,DRAW_LINE,STYLE_SOLID,2,InpSupportColor);
   SetIndexEmptyValue(0,EMPTY_VALUE); SetIndexEmptyValue(1,EMPTY_VALUE);
   IndicatorShortName("Support and resistance");
   return(INIT_SUCCEEDED);
}
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(InpLookback<1 || rates_total<InpLookback) return(0);
   ArraySetAsSeries(high,true); ArraySetAsSeries(low,true);
   ArraySetAsSeries(ResistanceBuffer,true); ArraySetAsSeries(SupportBuffer,true);
   double latestHigh=EMPTY_VALUE,latestLow=EMPTY_VALUE;
   for(int i=rates_total-1;i>=0;--i)
   {
      double oldHigh=latestHigh,oldLow=latestLow;
      if(i+InpLookback<=rates_total)
      {
         double hh=high[i],ll=low[i];
         for(int j=1;j<InpLookback;++j) { hh=MathMax(hh,high[i+j]); ll=MathMin(ll,low[i+j]); }
         if(high[i]>=hh) latestHigh=high[i];
         if(low[i]<=ll) latestLow=low[i];
      }
      ResistanceBuffer[i]=(latestHigh!=EMPTY_VALUE && latestHigh==oldHigh)?latestHigh:EMPTY_VALUE;
      SupportBuffer[i]=(latestLow!=EMPTY_VALUE && latestLow==oldLow)?latestLow:EMPTY_VALUE;
   }
   return(rates_total);
}
