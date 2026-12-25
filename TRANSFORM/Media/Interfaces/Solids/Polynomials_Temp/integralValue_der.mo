within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function integralValue_der
  "Time derivative of integral of polynomial p(u) from u_low to u_high (Leibniz rule)"
  extends Modelica.Icons.Function;
  input Real p[:] "Polynomial coefficients";
  input Real u_high "High integrand value";
  input Real u_low=0 "Low integrand value, default 0";
  input Real du_high "Rate of change of u_high";
  input Real du_low=0 "Rate of change of u_low";
  output Real dintegral=0.0 "Rate of change of the integral";
algorithm
  dintegral := evaluate(p, u_high)*du_high - evaluate(p, u_low)*du_low;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.integralValue\">integralValue</a> when the limits change at the rates <code>du_high</code> and <code>du_low</code>: the value of the polynomial at each limit times its rate, that of the lower limit subtracted. The coefficients are constant.</p>
</html>"));
end integralValue_der;
