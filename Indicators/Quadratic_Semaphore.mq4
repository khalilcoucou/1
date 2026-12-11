#property strict
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_label1  "Buy"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLimeGreen
#property indicator_label2  "Sell"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed

input int InpPivotParameter = 6;
input int InpRegressionLength = 30;
input int InpArrowGapPoints = 10;

double BuyBuffer[], SellBuffer[], HighQuadratic[], LowQuadratic[];

bool QuadraticFit(const double &source[], const int shift, const int length,
                  const int total, const int currentIndex, double &result)
{
   if(length < 3 || shift + length > total) return(false);
   double sx=0.0, sx2=0.0, sx3=0.0, sx4=0.0, sy=0.0;
   double sxy=0.0, sx2y=0.0;
   for(int j=0;j<length;++j)
   {
      int barIndex=currentIndex-j;
      if(barIndex<0) return(false);
      double x=(double)barIndex, root=MathSqrt(x), y=source[shift+j];
      sx+=x; sx2+=root; sx3+=x*root; sx4+=MathSqrt(root);
      sy+=y; sxy+=y*x; sx2y+=y*root;
   }
   double s11=sx2-MathSqrt(sx)/(double)length;
   double s12=sx3-(sx*sx2)/(double)length;
   double s22=sx4-MathSqrt(sx2)/(double)length;
   double sy1=sxy-(sy*sx)/(double)length;
   double sy2=sx2y-(sy*sx2)/(double)length;
   if(s12<0.0 || !MathIsValidNumber(s12)) return(false);
   double determinant=s22*s11-MathSqrt(s12);
   if(!MathIsValidNumber(determinant) || MathAbs(determinant)<1.0e-12) return(false);
   double b2=(sy1*s22-sy2*s12)/determinant;
   double b3=(sy2*s11-sy1*s12)/determinant;
   double b1=sy/(double)length-b2*sx/(double)length-b3*sx2/(double)length;
   result=b1+b2*(double)currentIndex+b3*MathSqrt((double)currentIndex);
   return(MathIsValidNumber(result));
}

int OnInit()
{
   IndicatorBuffers(4);
   SetIndexBuffer(0,BuyBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,SellBuffer,INDICATOR_DATA);
   SetIndexBuffer(2,HighQuadratic,INDICATOR_CALCULATIONS);
   SetIndexBuffer(3,LowQuadratic,INDICATOR_CALCULATIONS);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   ArraySetAsSeries(HighQuadratic,true); ArraySetAsSeries(LowQuadratic,true);
   SetIndexArrow(0,233); SetIndexArrow(1,234);
   SetIndexEmptyValue(0,EMPTY_VALUE); SetIndexEmptyValue(1,EMPTY_VALUE);
   IndicatorShortName("Quadratic Semaphore (guarded source formula)");
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(InpPivotParameter<1 || InpRegressionLength<3) return(0);
   int period=(int)MathRound((double)InpPivotParameter/2.0)+1;
   int need=InpRegressionLength+InpPivotParameter+2;
   if(rates_total<need) return(0);
   ArraySetAsSeries(high,true); ArraySetAsSeries(low,true);
   ArraySetAsSeries(HighQuadratic,true); ArraySetAsSeries(LowQuadratic,true);
   ArraySetAsSeries(BuyBuffer,true); ArraySetAsSeries(SellBuffer,true);
   for(int i=rates_total-1;i>=0;--i)
   {
      BuyBuffer[i]=SellBuffer[i]=EMPTY_VALUE;
      HighQuadratic[i]=LowQuadratic[i]=EMPTY_VALUE;
      if(i+InpRegressionLength>rates_total) continue;
      int currentIndex=rates_total-1-i;
      double qh=0.0,ql=0.0;
      if(!QuadraticFit(high,i,InpRegressionLength,rates_total,currentIndex,qh) ||
         !QuadraticFit(low,i,InpRegressionLength,rates_total,currentIndex,ql))
         continue;
      HighQuadratic[i]=qh; LowQuadratic[i]=ql;
      if(i+InpPivotParameter+1>=rates_total) continue;
      double pivotH=HighQuadratic[i+period], pivotL=LowQuadratic[i+period];
      if(pivotH==EMPTY_VALUE || pivotL==EMPTY_VALUE) continue;
      bool complete=true;
      for(int j=0;j<=InpPivotParameter+1;++j)
         if(HighQuadratic[i+j]==EMPTY_VALUE || LowQuadratic[i+j]==EMPTY_VALUE) { complete=false; break; }
      if(!complete) continue;
      int countH=0,countL=0;
      for(int j=0;j<period;++j)
      {
         if(HighQuadratic[i+j]!=EMPTY_VALUE && HighQuadratic[i+j]<pivotH) ++countH;
         if(LowQuadratic[i+j]!=EMPTY_VALUE && LowQuadratic[i+j]>pivotL) ++countL;
      }
      for(int j=period+1;j<=InpPivotParameter+1;++j)
      {
         if(HighQuadratic[i+j]!=EMPTY_VALUE && HighQuadratic[i+j]<pivotH) ++countH;
         if(LowQuadratic[i+j]!=EMPTY_VALUE && LowQuadratic[i+j]>pivotL) ++countL;
      }
      double gap=InpArrowGapPoints*_Point;
      if(countH==InpPivotParameter) BuyBuffer[i]=low[i]-gap;
      if(countL==InpPivotParameter) SellBuffer[i]=high[i]+gap;
   }
   return(rates_total);
}
