#property strict
#property indicator_chart_window
#property indicator_buffers 8
#property indicator_label1  "MVMA 1"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue
#property indicator_label2  "MVMA 2"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_label3  "Lead MVMA"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrBlack
#property indicator_label4  "Lead Equals MVMA2"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_label5  "Resistance (occurrence 0)"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrRed
#property indicator_label6  "Support (occurrence 0)"
#property indicator_type6   DRAW_LINE
#property indicator_color6  clrGreen
#property indicator_label7  "Resistance (occurrence 1)"
#property indicator_type7   DRAW_LINE
#property indicator_color7  clrFireBrick
#property indicator_label8  "Support (occurrence 1)"
#property indicator_type8   DRAW_LINE
#property indicator_color8  clrLimeGreen

input color InpResistanceColor = clrRed;
input color InpSupportColor = clrGreen;
double MVMA1[], MVMA2[], Lead[], CrossBuffer[], RSTT[], RSTB[], RSTT2[], RSTB2[];

double WMA(const double &src[], int shift, int period, int total)
{
   if(period<1 || shift+period>total) return(EMPTY_VALUE);
   double sum=0.0, weights=0.0;
   for(int j=0;j<period;++j) { int w=period-j; sum+=src[shift+j]*w; weights+=w; }
   return(sum/weights);
}
double HMA(const double &src[], int shift, int period, int total)
{
   int half=period/2, root=(int)MathRound(MathSqrt(period));
   if(half<1 || shift+period+root-1>total) return(EMPTY_VALUE);
   double temp[];
   ArrayResize(temp,root); ArraySetAsSeries(temp,true);
   for(int j=0;j<root;++j)
   {
      double a=WMA(src,shift+j,half,total), b=WMA(src,shift+j,period,total);
      if(a==EMPTY_VALUE || b==EMPTY_VALUE) return(EMPTY_VALUE);
      temp[j]=2.0*a-b;
   }
   double sum=0.0, weights=0.0;
   for(int j=0;j<root;++j) { int w=root-j; sum+=temp[j]*w; weights+=w; }
   return(sum/weights);
}

int OnInit()
{
   IndicatorBuffers(8);
   SetIndexBuffer(0,MVMA1,INDICATOR_DATA); SetIndexBuffer(1,MVMA2,INDICATOR_DATA);
   SetIndexBuffer(2,Lead,INDICATOR_DATA); SetIndexBuffer(3,CrossBuffer,INDICATOR_DATA);
   SetIndexBuffer(4,RSTT,INDICATOR_DATA); SetIndexBuffer(5,RSTB,INDICATOR_DATA);
   SetIndexBuffer(6,RSTT2,INDICATOR_DATA); SetIndexBuffer(7,RSTB2,INDICATOR_DATA);
   ArraySetAsSeries(MVMA1,true); ArraySetAsSeries(MVMA2,true); ArraySetAsSeries(Lead,true);
   ArraySetAsSeries(CrossBuffer,true); ArraySetAsSeries(RSTT,true); ArraySetAsSeries(RSTB,true);
   ArraySetAsSeries(RSTT2,true); ArraySetAsSeries(RSTB2,true);
   for(int k=0;k<8;++k) SetIndexEmptyValue(k,EMPTY_VALUE);
   SetIndexArrow(3,251);
   SetIndexStyle(4,DRAW_LINE,STYLE_SOLID,4,InpResistanceColor);
   SetIndexStyle(5,DRAW_LINE,STYLE_SOLID,4,InpSupportColor);
   SetIndexStyle(6,DRAW_LINE,STYLE_SOLID,9,InpResistanceColor);
   SetIndexStyle(7,DRAW_LINE,STYLE_SOLID,9,InpSupportColor);
   SetIndexShift(0,-1); SetIndexShift(1,-1); SetIndexShift(2,-1);
   IndicatorShortName("Momentum VMA KITKAT CROSS");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total<40) return(0);
   ArraySetAsSeries(close,true); ArraySetAsSeries(high,true); ArraySetAsSeries(low,true);
   ArraySetAsSeries(MVMA1,true); ArraySetAsSeries(MVMA2,true); ArraySetAsSeries(Lead,true);
   ArraySetAsSeries(CrossBuffer,true); ArraySetAsSeries(RSTT,true); ArraySetAsSeries(RSTB,true);
   ArraySetAsSeries(RSTT2,true); ArraySetAsSeries(RSTB2,true);
   double lastH0=EMPTY_VALUE,lastL0=EMPTY_VALUE,lastH1=EMPTY_VALUE,lastL1=EMPTY_VALUE;
   for(int i=rates_total-1;i>=0;--i)
   {
      double oldH0=lastH0,oldL0=lastL0,oldH1=lastH1,oldL1=lastL1;
      MVMA1[i]=HMA(close,i,25,rates_total);
      MVMA2[i]=HMA(close,i,21,rates_total);
      Lead[i]=HMA(close,i,9,rates_total);
      CrossBuffer[i]=EMPTY_VALUE;
      if(MVMA2[i]!=EMPTY_VALUE && Lead[i]!=EMPTY_VALUE && Lead[i]==MVMA2[i])
         CrossBuffer[i]=high[i]+10*_Point;
      if(i+16<=rates_total)
      {
         double hh=high[i],ll=low[i];
         for(int j=1;j<16;++j) { hh=MathMax(hh,high[i+j]); ll=MathMin(ll,low[i+j]); }
         if(high[i]>=hh) { lastH1=lastH0; lastH0=high[i]; }
         if(low[i]<=ll) { lastL1=lastL0; lastL0=low[i]; }
      }
      RSTT[i]=(lastH0!=EMPTY_VALUE && oldH0==lastH0)?lastH0:EMPTY_VALUE;
      RSTB[i]=(lastL0!=EMPTY_VALUE && oldL0==lastL0)?lastL0:EMPTY_VALUE;
      RSTT2[i]=(lastH1!=EMPTY_VALUE && oldH1==lastH1)?lastH1:EMPTY_VALUE;
      RSTB2[i]=(lastL1!=EMPTY_VALUE && oldL1==lastL1)?lastL1:EMPTY_VALUE;
   }
   return(rates_total);
}
