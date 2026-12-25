within TRANSFORM.Math;
function regExponent_cinterp_der "Derivative of regExponent_cinterp"
  extends TRANSFORM.Icons.Function;
  input Real x "Base of the power";
  input Real deltax=0.01 "Interpolation interval near 0";
  input Real z(max=3) = 0.5 "Exponent";
  input Real dx "Derivative of x";
  output Real dy "Derivative of the power";
protected
  Real C3;
  Real C1;
  Real deltax_abs;
algorithm
  // the derivative function here assumes that delta_x is constant
  deltax_abs := abs(deltax);
  if (x > deltax_abs) then
    dy := z.*x^(z-1)*dx;
  elseif (x < -deltax_abs) then
    dy := z.*(-x)^(z-1)*dx;
  else
    C1 := deltax_abs^(z - 1)*(3 - z)/2;
    C3 := deltax_abs^(z - 3)*(z - 1)/2;
    dy := dx*(C1 + 3*C3*x*x);
  end if;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Math.regExponent_cinterp\">regExponent_cinterp</a> for a constant <code>deltax</code> and <code>z</code>. A tool uses it by itself where it needs the derivative.</p>
</html>"));
end regExponent_cinterp_der;
