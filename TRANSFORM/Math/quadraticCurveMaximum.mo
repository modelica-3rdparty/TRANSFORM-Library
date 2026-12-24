within TRANSFORM.Math;
function quadraticCurveMaximum
  "Highest value of the parabola through three points, between the first and the last"
  extends TRANSFORM.Icons.Function;
  input Real[3] x_curve "Three points that define the abscissa curve";
  input Real[3] y_curve "Three points that define the ordinate curve";
  output Real y_max "Highest ordinate";
protected
  Real[3] c=quadraticCoefficients(x_curve, y_curve) "Coefficients of the parabola";
  Real x_vertex "Abscissa of the vertex";
algorithm
  y_max := max(y_curve);
  if c[3] < 0 then
    x_vertex := -c[2]/(2*c[3]);
    if x_vertex > min(x_curve) and x_vertex < max(x_curve) then
      y_max := max(y_max, c[1] + c[2]*x_vertex + c[3]*x_vertex*x_vertex);
    end if;
  end if;
  annotation (Documentation(info="<html>
<p>Returns the highest value that <a href=\"modelica://TRANSFORM.Math.quadraticCurve\">quadraticCurve</a> takes within the range of <code>x_curve</code>. It can lie between two points, above all three values of <code>y_curve</code>.</p>
</html>"));
end quadraticCurveMaximum;
