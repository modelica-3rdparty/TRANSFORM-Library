within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function secondDerivativeValue
  "Value of 2nd derivative of polynomial at abscissa value u"
  extends Modelica.Icons.Function;
  input Real p[:]
    "Polynomial coefficients (p[1] is coefficient of highest power)";
  input Real u "Abscissa value";
  output Real y "Value of 2nd derivative of polynomial at u";
protected
  Integer n=size(p, 1);
algorithm
  y := p[1]*(n - 1)*(n - 2);
  for j in 2:size(p, 1) - 2 loop
    y := p[j]*(n - j)*(n - j - 1) + u*y;
  end for;
  annotation (Documentation(info="<html>
<p>Second derivative, with respect to <code>u</code>, of the polynomial <code>p[1]*u^(n-1) + ... + p[n-1]*u + p[n]</code>, where <code>n</code> is the number of coefficients. The polynomial needs at least three coefficients.</p>
</html>"));
end secondDerivativeValue;
