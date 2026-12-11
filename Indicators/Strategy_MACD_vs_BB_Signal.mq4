#property strict
#property indicator_chart_window
#property indicator_buffers 10
#property indicator_label1  "MACD"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue
#property indicator_label2  "BB Basis"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrange
#property indicator_label3  "BB Upper"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrRed
#property indicator_label4  "BB Lower"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrGreen
#property indicator_label5  "Below Lower Fill"
#property indicator_type5   DRAW_FILLING
#property indicator_color5  clrGreen
#property indicator_label6  "Above Upper Fill"
#property indicator_type6   DRAW_FILLING
#property indicator_color6  clrRed
#property indicator_label7  "Buy"
#property indicator_type7   DRAW_ARROW
#property indicator_color7  clrLimeGreen
#property indicator_label8  "Sell"
#property indicator_type8   DRAW_ARROW
#property indicator_color8  clrRed

input int InpFastLength=8;
input int InpSlowLength=21;
input int InpBandLength=40;
input double InpBandDeviation=2.0;
input int InpArrowGapPoints=10;
double MacdBuffer[],BasisBuffer[],UpperBuffer[],LowerBuffer[];
double GreenA[],GreenB[],RedA[],RedB[],BuyBuffer[],SellBuffer[];

int OnInit()
{
   IndicatorBuffers(10);
   SetIndexBuffer(0,MacdBuffer,INDICATOR_DATA); SetIndexBuffer(1,BasisBuffer,INDICATOR_DATA);
   SetIndexBuffer(2,UpperBuffer,INDICATOR_DATA); SetIndexBuffer(3,LowerBuffer,INDICATOR_DATA);
   SetIndexBuffer(4,GreenA,INDICATOR_DATA); SetIndexBuffer(5,GreenB,INDICATOR_DATA);
   SetIndexBuffer(6,RedA,INDICATOR_DATA); SetIndexBuffer(7,RedB,INDICATOR_DATA);
   SetIndexBuffer(8,BuyBuffer,INDICATOR_DATA); SetIndexBuffer(9,SellBuffer,INDICATOR_DATA);
   ArraySetAsSeries(MacdBuffer,true); ArraySetAsSeries(BasisBuffer,true);
   ArraySetAsSeries(UpperBuffer,true); ArraySetAsSeries(LowerBuffer,true);
   ArraySetAsSeries(GreenA,true); ArraySetAsSeries(GreenB,true); ArraySetAsSeries(RedA,true); ArraySetAsSeries(RedB,true);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   for(int k=4;k<10;++k) SetIndexEmptyValue(k,EMPTY_VALUE);
   SetIndexStyle(0,DRAW_LINE,STYLE_SOLID,1,clrBlue);
   SetIndexStyle(1,DRAW_LINE,STYLE_SOLID,1,clrOrange);
   SetIndexStyle(2,DRAW_LINE,STYLE_SOLID,1,clrRed);
   SetIndexStyle(3,DRAW_LINE,STYLE_SOLID,1,clrGreen);
   SetIndexStyle(4,DRAW_FILLING,STYLE_SOLID,1,clrGreen); SetIndexStyle(5,DRAW_NONE);
   SetIndexStyle(6,DRAW_FILLING,STYLE_SOLID,1,clrRed); SetIndexStyle(7,DRAW_NONE);
   SetIndexStyle(8,DRAW_ARROW,STYLE_SOLID,1,clrLimeGreen); SetIndexArrow(8,233);
   SetIndexStyle(9,DRAW_ARROW,STYLE_SOLID,1,clrRed); SetIndexArrow(9,234);
   SetIndexLabel(8,"Buy"); SetIndexLabel(9,"Sell");
   IndicatorShortName("Strategy MACD vs BB signal");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
{
   if(rates_total<InpBandLength+InpSlowLength+1) return(0);
   ArraySetAsSeries(close,true); ArraySetAsSeries(high,true); ArraySetAsSeries(low,true);
   ArraySetAsSeries(MacdBuffer,true); ArraySetAsSeries(BasisBuffer,true);
   ArraySetAsSeries(UpperBuffer,true); ArraySetAsSeries(LowerBuffer,true);
   ArraySetAsSeries(GreenA,true); ArraySetAsSeries(GreenB,true); ArraySetAsSeries(RedA,true); ArraySetAsSeries(RedB,true);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   for(int i=rates_total-1;i>=0;--i)
   {
      GreenA[i]=GreenB[i]=RedA[i]=RedB[i]=BuyBuffer[i]=SellBuffer[i]=EMPTY_VALUE;
      int required=i+InpBandLength-1+InpSlowLength;
      if(required>rates_total) { MacdBuffer[i]=BasisBuffer[i]=UpperBuffer[i]=LowerBuffer[i]=EMPTY_VALUE; continue; }
      double macd=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i)-iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i);
      double mean=0.0;
      for(int j=0;j<InpBandLength;++j)
         mean+=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i+j)-iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i+j);
      mean/=InpBandLength;
      double variance=0.0;
      for(int j=0;j<InpBandLength;++j)
      {
         double d=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i+j)-iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i+j)-mean;
         variance+=d*d;
      }
      double dev=InpBandDeviation*MathSqrt(variance/InpBandLength);
      MacdBuffer[i]=macd; BasisBuffer[i]=mean; UpperBuffer[i]=mean+dev; LowerBuffer[i]=mean-dev;
      if(macd<LowerBuffer[i]) { GreenA[i]=macd; GreenB[i]=LowerBuffer[i]; }
      if(macd>UpperBuffer[i]) { RedA[i]=macd; RedB[i]=UpperBuffer[i]; }
      if(i+1<rates_total && MacdBuffer[i+1]!=EMPTY_VALUE && LowerBuffer[i+1]!=EMPTY_VALUE)
      {
         if(MacdBuffer[i+1]<LowerBuffer[i+1] && macd>LowerBuffer[i])
            BuyBuffer[i]=low[i]-InpArrowGapPoints*_Point;
         if(MacdBuffer[i+1]>UpperBuffer[i+1] && macd<UpperBuffer[i])
            SellBuffer[i]=high[i]+InpArrowGapPoints*_Point;
      }
   }
   return(rates_total);
}
