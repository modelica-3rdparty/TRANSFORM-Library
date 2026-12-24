within TRANSFORM.Math;
function cubicHermiteSpline "Cubic through two points with given slopes"
  extends TRANSFORM.Icons.Function;
 input Real x "Abscissa value";
  input Real x1 "Lower abscissa value";
  input Real x2 "Upper abscissa value";
  input Real y1 "Lower ordinate value";
  input Real y2 "Upper ordinate value";
  input Real y1d "Lower gradient";
  input Real y2d "Upper gradient";
  output Real y "Interpolated ordinate value";
protected
  Real h "Distance between x1 and x2";
  Real t "abscissa scaled with h, i.e., t=[0..1] within x=[x1..x2]";
  Real h00 "Basis function 00 of cubic Hermite spline";
  Real h10 "Basis function 10 of cubic Hermite spline";
  Real h01 "Basis function 01 of cubic Hermite spline";
  Real h11 "Basis function 11 of cubic Hermite spline";
  Real aux3 "t cube";
  Real aux2 "t square";
algorithm
  h := x2 - x1;
  if abs(h)>0 then
    // Regular case
    t := (x - x1)/h;
    aux3 :=t^3;
    aux2 :=t^2;
    h00 := 2*aux3 - 3*aux2 + 1;
    h10 := aux3 - 2*aux2 + t;
    h01 := -2*aux3 + 3*aux2;
    h11 := aux3 - aux2;
    y := y1*h00 + h*y1d*h10 + y2*h01 + h*y2d*h11;
  else
    // Degenerate case, x1 and x2 are identical, return step function
    y := (y1 + y2)/2;
  end if;
  annotation(smoothOrder=3, Documentation(info="<html>
<p>Cubic through two points with given values and slopes.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Outside the two points the cubic goes on and soon leaves the range of the values. <a href=\"modelica://TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation\">cubicHermiteSplineLinearExtrapolation</a> continues with a straight line.</li>
<li>The curve can go beyond the two values between the points, if the slopes are steep against the line that joins them.</li>
<li>With <code>x1 = x2</code> the result is the mean of <code>y1</code> and <code>y2</code>.</li>
</ul>
</html>"));
end cubicHermiteSpline;
