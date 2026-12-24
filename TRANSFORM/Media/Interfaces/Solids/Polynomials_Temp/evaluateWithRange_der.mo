within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function evaluateWithRange_der
  "Evaluate derivative of polynomial at a given abscissa value with extrapolation outside of the defined range"
  extends Modelica.Icons.Function;
  input Real p[:]
    "Polynomial coefficients (p[1] is coefficient of highest power)";
  input Real uMin "Polynomial valid in the range uMin .. uMax";
  input Real uMax "Polynomial valid in the range uMin .. uMax";
  input Real u "Abscissa value";
  input Real du "Delta of abscissa value";
  output Real dy "Value of derivative of polynomial at u";
algorithm
  if u < uMin then
    dy := evaluate_der(
      p,
      uMin,
      du);
  elseif u > uMax then
    dy := evaluate_der(
      p,
      uMax,
      du);
  else
    dy := evaluate_der(
      p,
      u,
      du);
  end if;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.evaluateWithRange\">evaluateWithRange</a> when <code>u</code> changes at the rate <code>du</code>. Outside the range the slope is that at the limit. The coefficients and the limits are constant.</p>
</html>"));
end evaluateWithRange_der;
