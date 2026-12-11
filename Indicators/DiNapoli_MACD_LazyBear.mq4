#property strict
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_color1 Green
#property indicator_color2 Red
#property indicator_color3 Teal

double PositiveHistogram[];
double NegativeHistogram[];
double SignalLine[];
double FastState[];
double SlowState[];

int OnInit()
{
   IndicatorShortName("DiNapoli MACD [LazyBear]");
   SetIndexBuffer(0, PositiveHistogram, INDICATOR_DATA);
   SetIndexBuffer(1, NegativeHistogram, INDICATOR_DATA);
   SetIndexBuffer(2, SignalLine, INDICATOR_DATA);
   ArraySetAsSeries(PositiveHistogram, true);
   ArraySetAsSeries(NegativeHistogram, true);
   ArraySetAsSeries(SignalLine, true);
   ArraySetAsSeries(FastState, true);
   ArraySetAsSeries(SlowState, true);
   SetIndexStyle(0, DRAW_HISTOGRAM, STYLE_SOLID, 2, clrLimeGreen);
   SetIndexLabel(0, "MACD positive");
   SetIndexStyle(1, DRAW_HISTOGRAM, STYLE_SOLID, 2, clrRed);
   SetIndexLabel(1, "MACD negative");
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, 2, clrTeal);
   SetIndexLabel(2, "Signal");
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
   ArrayResize(FastState, rates_total);
   ArrayResize(SlowState, rates_total);
   ArraySetAsSeries(FastState, true);
   ArraySetAsSeries(SlowState, true);
   double signalState = 0.0;
   for(int i = rates_total - 1; i >= 0; --i)
   {
      double priorFast = (i + 1 < rates_total) ? FastState[i + 1] : 0.0;
      double priorSlow = (i + 1 < rates_total) ? SlowState[i + 1] : 0.0;
      double priorSignal = (i + 1 < rates_total) ? SignalLine[i + 1] : 0.0;
      FastState[i] = priorFast + (2.0 / (1.0 + 8.3896)) * (close[i] - priorFast);
      SlowState[i] = priorSlow + (2.0 / (1.0 + 17.5185)) * (close[i] - priorSlow);
      double macd = FastState[i] - SlowState[i];
      signalState = priorSignal + (2.0 / (1.0 + 9.0503)) * (macd - priorSignal);
      SignalLine[i] = signalState;
      PositiveHistogram[i] = (macd >= 0.0) ? macd : EMPTY_VALUE;
      NegativeHistogram[i] = (macd < 0.0) ? macd : EMPTY_VALUE;
   }
   return rates_total;
}
