within TRANSFORM.Math;
function quadraticCoefficients
  "Coefficients of the parabola c[1] + c[2]*x + c[3]*x^2 through three points"

  extends TRANSFORM.Icons.Function;

  input Real[3] x "Abscissa points";
  input Real[3] y "Ordinate points";
  output Real[3] c "Quadratic coefficients";
protected
  Real[3] x2;
algorithm
  x2 :={x[1]^2,x[2]^2,x[3]^2}  "Squares of the abscissa points";
  /* Linear system to determine the coefficients:
  y[1] = c[1] + x[1]*c[2] + x[1]^2*c[3];
  y[2] = c[1] + x[2]*c[2] + x[2]^2*c[3];
  y[3] = c[1] + x[3]*c[2] + x[3]^2*c[3];
  */
  c :=Modelica.Math.Matrices.solve([ones(3),x,x2], y)
      "Coefficients of the parabola";
  annotation (Documentation(info="<html>
<p>Coefficients of the parabola <code>y = c[1] + c[2]*x + c[3]*x^2</code> through three points. <a href=\"modelica://TRANSFORM.Math.quadraticCurve\">quadraticCurve</a> evaluates it.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The points may be in any order, but no two may have the same <code>x</code>.</li>
</ul>
</html>"));
end quadraticCoefficients;
