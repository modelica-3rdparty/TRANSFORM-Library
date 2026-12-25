within TRANSFORM.Math;
function spliceTanh
  "Spline interpolation of two functions using the hyperbolic tangent"
  extends TRANSFORM.Icons.Function;
  input Real pos "Returned value for x-deltax >= 0";
  input Real neg "Returned value for x+deltax <= 0";
  input Real x "Function argument";
  input Real deltax=1 "Region around x with spline interpolation";
  output Real y "Smoothed result";
protected
  Real scaledX;
  Real scaledX1;
  Real y_int;
algorithm
  scaledX1 := x/deltax;
  scaledX := scaledX1*Modelica.Math.asin(1);
  if scaledX1 <= -0.999999999 then
    y_int := 0;
  elseif scaledX1 >= 0.999999999 then
    y_int := 1;
  else
    y_int := (Modelica.Math.tanh(Modelica.Math.tan(scaledX)) + 1)/2;
  end if;
  y := pos*y_int + (1 - y_int)*neg;
  annotation (smoothOrder=1,derivative=spliceTanh_der,
    Documentation(info="<html>
<p>Smooth change from <code>neg</code> to <code>pos</code> while <code>x</code> goes from <code>-deltax</code> to <code>deltax</code>. Outside, the result is exactly <code>neg</code> or <code>pos</code>. Both may depend on <code>x</code>, so two laws can be joined.</p>
<h4>Equations</h4>
<pre>y = neg + (pos - neg)*(1 + tanh(tan(pi/2*x/deltax)))/2   for abs(x) &lt; deltax</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>deltax</code> is half the width of the change and must be greater than zero.</li>
<li>Both <code>neg</code> and <code>pos</code> are calculated for every <code>x</code>, so both need a finite value everywhere.</li>
<li>If <code>neg</code> and <code>pos</code> are far apart at <code>x = 0</code>, the result can rise and fall within the change although both laws only rise.</li>
</ul>
</html>"));
end spliceTanh;
