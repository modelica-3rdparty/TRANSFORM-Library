within TRANSFORM.Math;
function quadraticCurve
  "Quadratic curve, including linear extrapolation beyond defined curve limits"
  extends Icons.Function;
  input Real x "abscissa value of interest";
  input Real[3] x_curve "Three points that define the abscissa curve";
  input Real[3] y_curve "Three points that define the ordinate curve";
  output Real y "Ordinate output at x";
protected
  Real[3] c=quadraticCoefficients(x_curve, y_curve)
    "Coefficients of quadratic power consumption curve";
  Real x_min=min(x_curve);
  Real x_max=max(x_curve);
  Real slope_21=(y_curve[2] - y_curve[1])/(x_curve[2] - x_curve[1]);
  Real slope_32=(y_curve[3] - y_curve[2])/(x_curve[3] - x_curve[2]);
algorithm
  // Outside the data: the line tangent to the quadratic at the end x leaves
  if x < x_min then
    y := c[1] + c[2]*x_min + c[3]*x_min*x_min + (x - x_min)*(c[2] + 2*c[3]*x_min);
  elseif x > x_max then
    y := c[1] + c[2]*x_max + c[3]*x_max*x_max + (x - x_max)*(c[2] + 2*c[3]*x_max);
  else
    y := c[1] + c[2]*x + c[3]*x*x;
  end if;
  if slope_32 > slope_21 then
    y := max(0.0, y);
  end if;
  annotation (Documentation(info="<html>
<p>Returns the quadratic through the three points (<code>x_curve</code>, <code>y_curve</code>).
Outside the range of <code>x_curve</code> it continues along the tangent of that quadratic at the
end <code>x</code> leaves. Where the slope rises from the first to the last point (a convex curve) the
result is not less than 0.</p>
</html>"));
end quadraticCurve;
