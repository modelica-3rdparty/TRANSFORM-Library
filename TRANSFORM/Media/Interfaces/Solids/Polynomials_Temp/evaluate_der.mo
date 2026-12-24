within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function evaluate_der
  "Evaluate derivative of polynomial at a given abscissa value"
  extends Modelica.Icons.Function;
  input Real p[:]
    "Polynomial coefficients (p[1] is coefficient of highest power)";
  input Real u "Abscissa value";
  input Real du "Delta of abscissa value";
  output Real dy "Value of derivative of polynomial at u";
protected
  Integer n=size(p, 1);
algorithm
  dy := p[1]*(n - 1);
  for j in 2:size(p, 1) - 1 loop
    dy := p[j]*(n - j) + u*dy;
  end for;
  dy := dy*du;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.evaluate\">evaluate</a> when <code>u</code> changes at the rate <code>du</code>. The coefficients are constant.</p>
</html>"));
end evaluate_der;
