within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function integralValue_der
  "Time derivative of integral of polynomial p(u) from u_low to u_high, assuming only u_high as time-dependent (Leibniz rule)"
  extends Modelica.Icons.Function;
  input Real p[:] "Polynomial coefficients";
  input Real u_high "High integrand value";
  input Real u_low=0 "Low integrand value, default 0";
  input Real du_high "High integrand value";
  input Real du_low=0 "Low integrand value, default 0";
  output Real dintegral=0.0 "Integral of polynomial p from u_low to u_high";
algorithm
  dintegral := evaluate(p, u_high)*du_high;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.integralValue\">integralValue</a> when <code>u_high</code> changes at the rate <code>du_high</code>: the value of the polynomial at <code>u_high</code> times <code>du_high</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The lower limit counts as constant: <code>du_low</code> is not used.</li>
</ul>
</html>"));
end integralValue_der;
