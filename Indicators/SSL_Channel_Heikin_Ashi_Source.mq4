#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_label1  "SSL Down"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_label2  "SSL Up"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrLime

input int InpLength=13;
double SSLDownBuffer[], SSLUpBuffer[];

int OnInit()
{
   IndicatorBuffers(2);
   SetIndexBuffer(0,SSLDownBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SSLUpBuffer,INDICATOR_DATA);
   ArraySetAsSeries(SSLDownBuffer,true); ArraySetAsSeries(SSLUpBuffer,true);
   IndicatorShortName("SSL Channel (source uses chart OHLC)");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(InpLength<1 || rates_total<InpLength) return(0);
   ArraySetAsSeries(high,true); ArraySetAsSeries(low,true); ArraySetAsSeries(close,true);
   ArraySetAsSeries(SSLDownBuffer,true); ArraySetAsSeries(SSLUpBuffer,true);
   int hlv=0;
   for(int i=rates_total-1;i>=0;--i)
   {
      double maHigh=iMA(NULL,0,InpLength,0,MODE_SMA,PRICE_HIGH,i);
      double maLow=iMA(NULL,0,InpLength,0,MODE_SMA,PRICE_LOW,i);
      if(i+InpLength>rates_total) { SSLDownBuffer[i]=SSLUpBuffer[i]=EMPTY_VALUE; continue; }
      if(close[i]>maHigh) hlv=1;
      else if(close[i]<maLow) hlv=-1;
      SSLDownBuffer[i]=(hlv<0?maHigh:maLow);
      SSLUpBuffer[i]=(hlv<0?maLow:maHigh);
   }
   return(rates_total);
}
