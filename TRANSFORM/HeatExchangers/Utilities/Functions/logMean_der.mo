within TRANSFORM.HeatExchangers.Utilities.Functions;
function logMean_der "Derivative of logMean"
//   For small differences a numerically safe approximation is used.
  input Real dTx "Temperature difference 1";
  input Real dTy "Temperature difference 2";
  input Real small_dT =  1.0 "Difference below which the log mean is blended";
  input Real tol=0.05 "Relative difference of x and y below which a series is used";
  input Real dx "Derivative of temperature difference 1";
  input Real dy "Derivative of temperature difference 2";
  output Real dlmTd "Derivative of the logarithmic mean";
protected
  Real x "Absolute value of dTx";
  Real y "Absolute value of dTy";
  Real xmy2;
  Real lxy;
  Real lxy2;
  Real minder;
  Real maxder;
  Real minder2;
algorithm
  x := abs(dTx);
  y := abs(dTy);
  lxy := Modelica.Math.log(max(Modelica.Constants.small, x)/max(Modelica.Constants.small, y));
  lxy2 := lxy*lxy;
  if sign(dTx) <> sign(dTy) then // crossed T-gradients, no use of log-mean
    if dTx < dTy then
      minder := dx;
      maxder := dy;
    else
      minder := dy;
      maxder := dx;
    end if;
    dlmTd := TRANSFORM.Math.spliceTanh_der(0.5*max(dTx,dTy),0, min(dTx,dTy)+small_dT/4,small_dT/4,
             maxder/2, 0, minder, 0)
           + TRANSFORM.Math.spliceTanh_der(0.5*min(dTx,dTy),0,-max(dTx,dTy)+small_dT/4,small_dT/4,
             minder/2, 0, -maxder, 0);
  else
  if (x >= small_dT) and (y >= small_dT) and abs(x-y) > tol*max(x,y) then
    dlmTd :=  (1/lxy - (x-y)/(x*lxy2))*dx + ((x-y)/(y*lxy2)-1/lxy)*dy
        "standard logmean expression";
  elseif (abs(x-y) < tol*max(x,y)) then
    xmy2 := (x - y)*(x - y);
    dlmTd := ((dx + dy)*(1 - ((1 - xmy2/(2.0*x*y))*
    xmy2)/(12.0*x*y)))/2.0 + (((dy*(1 - xmy2/(2.0*x*y))*xmy2)/(12.0*x*y*y) -
    ((dx - dy)*(1 - xmy2/(2.0*x*y))*(x - y))/(6.0*x*y) - (((dy*xmy2)/(2.0*x*y
    *y) - ((dx - dy)*(x - y))/(x*y) + (dx*xmy2)/(2.0*x*x*y))*xmy2)/(12.0*x*y)
     + (dx*(1 - xmy2/(2.0*x*y))*xmy2)/(12.0*x*x*y))*(x + y))/2.0;
    elseif ((x < small_dT) or (y < small_dT)) and min(x,y)>0 then
      minder2 := sign(dTx)*(if x < y then dx else dy);
      dlmTd := TRANSFORM.Math.spliceTanh_der(
        sign(dTx)*(x - y)/Modelica.Math.log(x/y),
        0.5*(dTx + dTy),
        min(x, y) - small_dT/2,
        small_dT/2,
        (1/lxy - (x - y)/(x*lxy2))*dx + ((x - y)/(y*lxy2) - 1/lxy)*dy,
        (dx + dy)/2,
        minder2,
        0);
    else
      dlmTd := 0.5*(dx + dy);
    end if;
  end if;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.HeatExchangers.Utilities.Functions.logMean\">logMean</a> for a constant <code>small_dT</code> and <code>tol</code>. A tool uses it by itself where it needs the derivative.</p>
</html>"));
end logMean_der;
