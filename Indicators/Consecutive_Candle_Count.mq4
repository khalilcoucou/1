#property strict
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_color1 Green
#property indicator_color2 Red

double DownRunBuffer[];
double UpRunBuffer[];

int OnInit()
{
   IndicatorShortName("Consecutive Candle Count");
   SetIndexBuffer(0, DownRunBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, UpRunBuffer, INDICATOR_DATA);
   ArraySetAsSeries(DownRunBuffer, true);
   ArraySetAsSeries(UpRunBuffer, true);
   SetIndexStyle(0, DRAW_HISTOGRAM, STYLE_SOLID, 2, clrLimeGreen);
   SetIndexLabel(0, "Bars since down candle");
   SetIndexStyle(1, DRAW_HISTOGRAM, STYLE_SOLID, 2, clrRed);
   SetIndexLabel(1, "Bars since up candle");
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   ArraySetAsSeries(close, true);
   if(rates_total < 2) return 0;
   int downRun = 0;
   int upRun = 0;
   for(int i = rates_total - 1; i >= 0; --i)
   {
      if(i == rates_total - 1)
      {
         DownRunBuffer[i] = 0.0;
         UpRunBuffer[i] = 0.0;
         continue;
      }

      bool barUp = close[i] > close[i + 1];
      bool barDown = close[i] < close[i + 1];
      downRun = barDown ? 0 : downRun + 1;
      upRun = barUp ? 0 : upRun + 1;
      DownRunBuffer[i] = downRun;
      UpRunBuffer[i] = -upRun;
   }
   return rates_total;
}
