within TRANSFORM.Math;
function integral_TrapezoidalRule "Integral of array y(x) using the trapezoidal rule"
  extends TRANSFORM.Icons.Function;
  input Real[:] x "Abscissa values, in order";
  input Real[size(x,1)] y "Ordinate values";
  output Real integral "Resulting integral";
protected
  Integer n = size(x,1);
  Real[n-1] dx;
algorithm
  integral := 0;
  for i in 1:n-1 loop
    dx[i] := x[i+1] - x[i];
    integral := integral + 0.5*dx[i]*(y[i+1]+y[i]);
  end for;
  annotation (Documentation(info="<html>
<p>Integral of a curve given by points, with a straight line between neighboring points.</p>
<h4>Equations</h4>
<pre>integral = sum((x[i+1] - x[i])*(y[i+1] + y[i])/2 for i in 1:n-1)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The points must be in order. With decreasing <code>x</code> the integral changes its sign.</li>
<li>A single point gives zero.</li>
</ul>
</html>"));
end integral_TrapezoidalRule;
