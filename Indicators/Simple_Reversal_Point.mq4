#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_label1  "Buy"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLimeGreen
#property indicator_label2  "Sell"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed

input int InpArrowGapPoints=10;
double BuyBuffer[],SellBuffer[];

double HighestAt(const double &a[],int shift,int period,int total)
{
   if(shift+period>total) return(EMPTY_VALUE);
   double value=a[shift];
   for(int j=1;j<period;++j) value=MathMax(value,a[shift+j]);
   return(value);
}
double LowestAt(const double &a[],int shift,int period,int total)
{
   if(shift+period>total) return(EMPTY_VALUE);
   double value=a[shift];
   for(int j=1;j<period;++j) value=MathMin(value,a[shift+j]);
   return(value);
}
int OnInit()
{
   IndicatorBuffers(2);
   SetIndexBuffer(0,BuyBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SellBuffer,INDICATOR_DATA);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   SetIndexArrow(0,233); SetIndexArrow(1,234);
   SetIndexEmptyValue(0,EMPTY_VALUE); SetIndexEmptyValue(1,EMPTY_VALUE);
   IndicatorShortName("Simple Reversal Point");
   return(INIT_SUCCEEDED);
}
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(rates_total<53) return(0);
   ArraySetAsSeries(open,true); ArraySetAsSeries(high,true); ArraySetAsSeries(low,true); ArraySetAsSeries(close,true);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   for(int i=rates_total-1;i>=0;--i)
   {
      BuyBuffer[i]=SellBuffer[i]=EMPTY_VALUE;
      if(i+52>=rates_total) continue;
      bool c1=close[i+1]<open[i+1] && close[i]>open[i];
      bool c2=close[i]>open[i+1];
      double low3=LowestAt(low,i,3,rates_total);
      bool c3=false;
      for(int lag=1;lag<=3;++lag)
      {
         double low50=LowestAt(low,i+lag,50,rates_total);
         if(low50!=EMPTY_VALUE && low3<low50) c3=true;
      }
      if(c1 && c2 && c3) BuyBuffer[i]=low[i]-InpArrowGapPoints*_Point;

      bool c4=close[i+1]>open[i+1] && close[i]<open[i];
      bool c5=close[i]<open[i+1];
      double high3=HighestAt(high,i,3,rates_total);
      bool c6=false;
      for(int lag=1;lag<=3;++lag)
      {
         double high50=HighestAt(high,i+lag,50,rates_total);
         if(high50!=EMPTY_VALUE && high3>high50) c6=true;
      }
      if(c4 && c5 && c6) SellBuffer[i]=high[i]+InpArrowGapPoints*_Point;
   }
   return(rates_total);
}
