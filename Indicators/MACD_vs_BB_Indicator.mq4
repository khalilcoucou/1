#property strict
#property indicator_separate_window
#property indicator_buffers 8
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
#property indicator_label5  "MACD Below Lower Fill"
#property indicator_type5   DRAW_FILLING
#property indicator_color5  clrGreen
#property indicator_label6  "MACD Above Upper Fill"
#property indicator_type6   DRAW_FILLING
#property indicator_color6  clrRed

input int InpFastLength = 8;
input int InpSlowLength = 21;
input int InpBandLength = 40;
input double InpBandDeviation = 2.0;

double MacdBuffer[], BasisBuffer[], UpperBuffer[], LowerBuffer[];
double GreenFillA[], GreenFillB[], RedFillA[], RedFillB[];

int OnInit()
{
   IndicatorBuffers(8);
   SetIndexBuffer(0, MacdBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, BasisBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, UpperBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, LowerBuffer, INDICATOR_DATA);
   SetIndexBuffer(4, GreenFillA, INDICATOR_DATA);
   SetIndexBuffer(5, GreenFillB, INDICATOR_DATA);
   SetIndexBuffer(6, RedFillA, INDICATOR_DATA);
   SetIndexBuffer(7, RedFillB, INDICATOR_DATA);
   ArraySetAsSeries(MacdBuffer,true); ArraySetAsSeries(BasisBuffer,true);
   ArraySetAsSeries(UpperBuffer,true); ArraySetAsSeries(LowerBuffer,true);
   ArraySetAsSeries(GreenFillA,true); ArraySetAsSeries(GreenFillB,true);
   ArraySetAsSeries(RedFillA,true); ArraySetAsSeries(RedFillB,true);
   SetIndexStyle(0,DRAW_LINE,STYLE_SOLID,1,clrBlue);
   SetIndexStyle(1,DRAW_LINE,STYLE_SOLID,1,clrOrange);
   SetIndexStyle(2,DRAW_LINE,STYLE_SOLID,1,clrRed);
   SetIndexStyle(3,DRAW_LINE,STYLE_SOLID,1,clrGreen);
   SetIndexStyle(4,DRAW_FILLING,STYLE_SOLID,1,clrGreen);
   SetIndexStyle(5,DRAW_NONE);
   SetIndexStyle(6,DRAW_FILLING,STYLE_SOLID,1,clrRed);
   SetIndexStyle(7,DRAW_NONE);
   SetIndexLabel(0,"MACD"); SetIndexLabel(1,"BB Basis");
   SetIndexLabel(2,"BB Upper"); SetIndexLabel(3,"BB Lower");
   SetIndexLabel(4,"MACD below lower"); SetIndexLabel(6,"MACD above upper");
   SetIndexEmptyValue(4, EMPTY_VALUE); SetIndexEmptyValue(5, EMPTY_VALUE);
   SetIndexEmptyValue(6, EMPTY_VALUE); SetIndexEmptyValue(7, EMPTY_VALUE);
   IndicatorShortName("MACD vs BB Indicator");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < MathMax(InpSlowLength, InpBandLength) + 1) return(0);
   ArraySetAsSeries(close,true);
   for(int i=rates_total-1; i>=0; --i)
   {
      GreenFillA[i]=GreenFillB[i]=RedFillA[i]=RedFillB[i]=EMPTY_VALUE;
      if(i+InpBandLength-1+InpSlowLength>rates_total)
      { MacdBuffer[i]=BasisBuffer[i]=UpperBuffer[i]=LowerBuffer[i]=EMPTY_VALUE; continue; }
      double fast=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i);
      double slow=iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i);
      double macd=fast-slow;
      double mean=0.0;
      for(int j=0;j<InpBandLength;++j)
      {
         double v=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i+j)
                 -iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i+j);
         mean+=v;
      }
      mean/=InpBandLength;
      double variance=0.0;
      for(int j=0;j<InpBandLength;++j)
      {
         double v=iMA(NULL,0,InpFastLength,0,MODE_SMA,PRICE_CLOSE,i+j)
                 -iMA(NULL,0,InpSlowLength,0,MODE_SMA,PRICE_CLOSE,i+j)-mean;
         variance+=v*v;
      }
      double dev=InpBandDeviation*MathSqrt(variance/InpBandLength);
      MacdBuffer[i]=macd; BasisBuffer[i]=mean;
      UpperBuffer[i]=mean+dev; LowerBuffer[i]=mean-dev;
      if(macd<LowerBuffer[i]) { GreenFillA[i]=macd; GreenFillB[i]=LowerBuffer[i]; }
      if(macd>UpperBuffer[i]) { RedFillA[i]=macd; RedFillB[i]=UpperBuffer[i]; }
   }
   return(rates_total);
}
