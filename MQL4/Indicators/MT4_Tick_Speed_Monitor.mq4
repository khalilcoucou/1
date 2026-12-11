#property strict
#property indicator_chart_window
#property indicator_buffers 2

#define MAX_TICK_SAMPLES 8192

input int    WindowSeconds       = 5;
input double MinimumTicksPerSec  = 2.0;
input double MinimumMovePoints   = 10.0;
input double ArrowOffsetPoints   = 10.0;

double BuySignalBuffer[];
double SellSignalBuffer[];

uint TickTimes[MAX_TICK_SAMPLES];
double TickPrices[MAX_TICK_SAMPLES];
int TickHead = 0;
int TickCount = 0;
long LastTickVolume = -1;
datetime LastBarTime = 0;
string InfoLabelName;

void AddTick(const uint tickTime, const double price)
{
   int position;

   if(TickCount < MAX_TICK_SAMPLES)
   {
      position = (TickHead + TickCount) % MAX_TICK_SAMPLES;
      TickCount++;
   }
   else
   {
      position = TickHead;
      TickHead = (TickHead + 1) % MAX_TICK_SAMPLES;
   }

   TickTimes[position] = tickTime;
   TickPrices[position] = price;
}

void UpdateInfo(const string text)
{
   if(ObjectFind(0, InfoLabelName) >= 0)
      ObjectSetString(0, InfoLabelName, OBJPROP_TEXT, text);
}

int OnInit()
{
   if(WindowSeconds < 1 || MinimumTicksPerSec < 0.0 ||
      MinimumMovePoints < 0.0 || ArrowOffsetPoints < 0.0)
      return(INIT_PARAMETERS_INCORRECT);

   IndicatorShortName("MT4 Tick Speed Monitor");

   SetIndexBuffer(0, BuySignalBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SellSignalBuffer, INDICATOR_DATA);
   ArraySetAsSeries(BuySignalBuffer, true);
   ArraySetAsSeries(SellSignalBuffer, true);

   SetIndexStyle(0, DRAW_ARROW, STYLE_SOLID, 1, clrLimeGreen);
   SetIndexArrow(0, 233);
   SetIndexLabel(0, "BUY");
   SetIndexEmptyValue(0, EMPTY_VALUE);

   SetIndexStyle(1, DRAW_ARROW, STYLE_SOLID, 1, clrTomato);
   SetIndexArrow(1, 234);
   SetIndexLabel(1, "SELL");
   SetIndexEmptyValue(1, EMPTY_VALUE);

   InfoLabelName = "TickSpeedMonitor_" + IntegerToString(ChartID());
   if(ObjectFind(0, InfoLabelName) < 0 &&
      !ObjectCreate(0, InfoLabelName, OBJ_LABEL, 0, 0, 0))
      return(INIT_FAILED);

   ObjectSetInteger(0, InfoLabelName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, InfoLabelName, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, InfoLabelName, OBJPROP_YDISTANCE, 18);
   ObjectSetInteger(0, InfoLabelName, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, InfoLabelName, OBJPROP_FONTSIZE, 10);
   ObjectSetString(0, InfoLabelName, OBJPROP_FONT, "Arial");
   ObjectSetString(0, InfoLabelName, OBJPROP_TEXT, "Waiting for incoming ticks...");

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   ObjectDelete(0, InfoLabelName);
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 1)
      return(0);

   ArraySetAsSeries(time, true);
   ArraySetAsSeries(tick_volume, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(close, true);

   if(prev_calculated == 0)
   {
      ArrayInitialize(BuySignalBuffer, EMPTY_VALUE);
      ArrayInitialize(SellSignalBuffer, EMPTY_VALUE);
      TickHead = 0;
      TickCount = 0;
      LastTickVolume = -1;
      LastBarTime = 0;
   }

   if(time[0] != LastBarTime || tick_volume[0] != LastTickVolume)
   {
      AddTick(GetTickCount(), close[0]);
      LastBarTime = time[0];
      LastTickVolume = tick_volume[0];
   }

   BuySignalBuffer[0] = EMPTY_VALUE;
   SellSignalBuffer[0] = EMPTY_VALUE;

   uint now = GetTickCount();
   uint windowMilliseconds = (uint)(WindowSeconds * 1000);
   int recentCount = 0;
   uint oldestRecentTickTime = now;
   double oldestPrice = 0.0;
   double newestPrice = 0.0;
   double newerPrice = 0.0;
   double squaredMoves = 0.0;

   for(int i = TickCount - 1; i >= 0; i--)
   {
      int position = (TickHead + i) % MAX_TICK_SAMPLES;
      uint age = (uint)(now - TickTimes[position]);
      if(age > windowMilliseconds)
         break;

      if(recentCount == 0)
      {
         oldestRecentTickTime = TickTimes[position];
         newestPrice = TickPrices[position];
      }
      else
      {
         double movePoints = (TickPrices[position] - newerPrice) / Point;
         squaredMoves += movePoints * movePoints;
      }

      oldestPrice = TickPrices[position];
      newerPrice = TickPrices[position];
      oldestRecentTickTime = TickTimes[position];
      recentCount++;
   }

   if(recentCount < 2)
   {
      UpdateInfo("Waiting for more ticks in the measurement window...");
      return(rates_total);
   }

   uint elapsedMilliseconds = (uint)(now - oldestRecentTickTime);
   if(elapsedMilliseconds == 0)
      elapsedMilliseconds = 1;
   double ticksPerSecond = (recentCount - 1) * 1000.0 / elapsedMilliseconds;

   double netMovePoints = (newestPrice - oldestPrice) / Point;
   double realizedVolatilityPoints = MathSqrt(squaredMoves);
   string state = "No fast directional move";

   if(ticksPerSecond >= MinimumTicksPerSec &&
      MathAbs(netMovePoints) >= MinimumMovePoints)
   {
      if(netMovePoints > 0.0)
      {
         BuySignalBuffer[0] = low[0] - ArrowOffsetPoints * Point;
         state = "BUY | rapid upward move";
      }
      else
      {
         SellSignalBuffer[0] = high[0] + ArrowOffsetPoints * Point;
         state = "SELL | rapid downward move";
      }
   }

   UpdateInfo(StringFormat("%s | ticks/sec: %.1f | net: %.1f points | realized move: %.1f points",
                           state, ticksPerSecond, netMovePoints,
                           realizedVolatilityPoints));

   return(rates_total);
}
