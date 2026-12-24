within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function derivativeValue
  "Value of derivative of polynomial at abscissa value u"
  extends Modelica.Icons.Function;
  input Real p[:]
    "Polynomial coefficients (p[1] is coefficient of highest power)";
  input Real u "Abscissa value";
  output Real y "Value of derivative of polynomial at u";
protected
  Integer n=size(p, 1);
algorithm
  y := p[1]*(n - 1);
  for j in 2:size(p, 1) - 1 loop
    y := p[j]*(n - j) + u*y;
  end for;
  annotation (derivative(zeroDerivative=p) = derivativeValue_der,
    Documentation(info="<html>
<p>Slope, with respect to <code>u</code>, of the polynomial <code>p[1]*u^(n-1) + ... + p[n-1]*u + p[n]</code>, where <code>n</code> is the number of coefficients. The polynomial needs at least two coefficients.</p>
</html>"));
end derivativeValue;
