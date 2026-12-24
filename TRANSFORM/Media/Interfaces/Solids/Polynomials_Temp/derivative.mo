within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function derivative "Derivative of polynomial"
  extends Modelica.Icons.Function;
  input Real p1[:]
    "Polynomial coefficients (p1[1] is coefficient of highest power)";
  output Real p2[size(p1, 1) - 1] "Derivative of polynomial p1";
protected
  Integer n=size(p1, 1);
algorithm
  for j in 1:n - 1 loop
    p2[j] := p1[j]*(n - j);
  end for;
  annotation (Documentation(info="<html>
<p>Coefficients of the derivative of a polynomial, one fewer than those of the polynomial, highest power first: <code>{3,2,5}</code>, which is 3*u^2 + 2*u + 5, gives <code>{6,2}</code>. For the value at one point use <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.derivativeValue\">derivativeValue</a>.</p>
</html>"));
end derivative;
