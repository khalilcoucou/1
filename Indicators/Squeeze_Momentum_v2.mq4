#property strict
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_label1  "Momentum"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue
#property indicator_label2  "Signal"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_label3  "Squeeze On"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrBlack
#property indicator_label4  "Squeeze Off"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrGray
#property indicator_label5  "No Squeeze"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrBlue

input int InpBBLength=20;
input double InpBBMultiplier=2.0;
input int InpKCLength=20;
input double InpKCMultiplier=1.5;
input int InpSignalPeriod=5;
input bool InpUseTrueRange=true;
double MomentumBuffer[], SignalBuffer[], SqzOnBuffer[], SqzOffBuffer[], NoSqzBuffer[];

double SMA(const double &a[],int shift,int period,int total)
{
   if(period<1 || shift+period>total) return(EMPTY_VALUE);
   double sum=0.0;
   for(int j=0;j<period;++j) sum+=a[shift+j];
   return(sum/period);
}
double StdDev(const double &a[],int shift,int period,int total)
{
   double mean=SMA(a,shift,period,total);
   if(mean==EMPTY_VALUE) return(EMPTY_VALUE);
   double sum=0.0;
   for(int j=0;j<period;++j) { double d=a[shift+j]-mean; sum+=d*d; }
   return(MathSqrt(sum/period));
}
double LinRegCurrent(const double &a[],int shift,int period,int total)
{
   if(period<1 || shift+period>total) return(EMPTY_VALUE);
   double sx=0.0,sy=0.0,sxx=0.0,sxy=0.0;
   for(int j=0;j<period;++j)
   {
      double x=(double)(period-1-j),y=a[shift+j];
      sx+=x; sy+=y; sxx+=x*x; sxy+=x*y;
   }
   double den=period*sxx-sx*sx;
   if(MathAbs(den)<1.0e-12) return(a[shift]);
   double slope=(period*sxy-sx*sy)/den;
   double intercept=(sy-slope*sx)/period;
   return(intercept+slope*(period-1));
}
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
   IndicatorBuffers(5);
   SetIndexBuffer(0,MomentumBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SignalBuffer,INDICATOR_DATA);
   SetIndexBuffer(2,SqzOnBuffer,INDICATOR_DATA);
   SetIndexBuffer(3,SqzOffBuffer,INDICATOR_DATA);
   SetIndexBuffer(4,NoSqzBuffer,INDICATOR_DATA);
   ArraySetAsSeries(MomentumBuffer,true); ArraySetAsSeries(SignalBuffer,true);
   ArraySetAsSeries(SqzOnBuffer,true); ArraySetAsSeries(SqzOffBuffer,true); ArraySetAsSeries(NoSqzBuffer,true);
   for(int k=2;k<5;++k) { SetIndexArrow(k,159); SetIndexEmptyValue(k,EMPTY_VALUE); }
   IndicatorShortName("Squeeze Momentum Indicator v2");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   int longest=MathMax(MathMax(InpBBLength,InpKCLength),InpSignalPeriod);
   if(rates_total<longest+InpKCLength-1) return(0);
   ArraySetAsSeries(close,true); ArraySetAsSeries(high,true); ArraySetAsSeries(low,true);
   ArraySetAsSeries(MomentumBuffer,true); ArraySetAsSeries(SignalBuffer,true);
   ArraySetAsSeries(SqzOnBuffer,true); ArraySetAsSeries(SqzOffBuffer,true); ArraySetAsSeries(NoSqzBuffer,true);
   double tr[];
   ArrayResize(tr,rates_total); ArraySetAsSeries(tr,true);
   for(int i=rates_total-1;i>=0;--i)
   {
      double prevClose=(i+1<rates_total?close[i+1]:close[i]);
      tr[i]=MathMax(high[i]-low[i],MathMax(MathAbs(high[i]-prevClose),MathAbs(low[i]-prevClose)));
   }
   double raw[];
   ArrayResize(raw,rates_total); ArraySetAsSeries(raw,true);
   for(int i=rates_total-1;i>=0;--i)
   {
      MomentumBuffer[i]=SignalBuffer[i]=EMPTY_VALUE;
      SqzOnBuffer[i]=SqzOffBuffer[i]=NoSqzBuffer[i]=EMPTY_VALUE;
      raw[i]=EMPTY_VALUE;
      if(i+MathMax(InpBBLength,InpKCLength)+InpKCLength-1>rates_total) continue;
      double bbBasis=SMA(close,i,InpBBLength,rates_total);
      double bbDev=InpBBMultiplier*StdDev(close,i,InpBBLength,rates_total);
      double bbU=bbBasis+bbDev,bbL=bbBasis-bbDev;
      double kcBasis=SMA(close,i,InpKCLength,rates_total);
      double rangeSum=0.0;
      for(int j=0;j<InpKCLength;++j) rangeSum+=(InpUseTrueRange?tr[i+j]:high[i+j]-low[i+j]);
      double rangeMean=rangeSum/InpKCLength;
      double kcU=kcBasis+rangeMean*InpKCMultiplier, kcL=kcBasis-rangeMean*InpKCMultiplier;
      bool on=(bbL>kcL && bbU<kcU);
      bool off=(bbL<kcL && bbU>kcU);
      if(on) SqzOnBuffer[i]=0.0;
      else if(off) SqzOffBuffer[i]=0.0;
      else NoSqzBuffer[i]=0.0;
      double hh=HighestAt(high,i,InpKCLength,rates_total);
      double ll=LowestAt(low,i,InpKCLength,rates_total);
      double sma=SMA(close,i,InpKCLength,rates_total);
      double val1=(hh+ll)/2.0;
      double val2=(val1+sma)/2.0;
      raw[i]=close[i]-val2;
   }
   for(int i=rates_total-1;i>=0;--i)
   {
      if(raw[i]==EMPTY_VALUE || i+InpKCLength>rates_total) continue;
      double mom=LinRegCurrent(raw,i,InpKCLength,rates_total);
      MomentumBuffer[i]=mom;
      if(i+InpSignalPeriod<=rates_total)
      {
         double sum=0.0; bool valid=true;
         for(int j=0;j<InpSignalPeriod;++j)
         { if(MomentumBuffer[i+j]==EMPTY_VALUE) { valid=false; break; } sum+=MomentumBuffer[i+j]; }
         if(valid) SignalBuffer[i]=sum/InpSignalPeriod;
      }
   }
   return(rates_total);
}
