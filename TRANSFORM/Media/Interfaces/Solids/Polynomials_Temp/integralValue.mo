within TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;
function integralValue "Integral of polynomial p(u) from u_low to u_high"
  extends Modelica.Icons.Function;
  input Real p[:] "Polynomial coefficients";
  input Real u_high "High integrand value";
  input Real u_low=0 "Low integrand value, default 0";
  output Real integral=0.0 "Integral of polynomial p from u_low to u_high";
protected
  Integer n=size(p, 1) "Degree of integrated polynomial";
  Real y_low=0 "Value at lower integrand";
algorithm
  for j in 1:n loop
    integral := u_high*(p[j]/(n - j + 1) + integral);
    y_low := u_low*(p[j]/(n - j + 1) + y_low);
  end for;
  integral := integral - y_low;
  annotation (derivative(zeroDerivative=p) = integralValue_der,
    Documentation(info="<html>
<p>Integral of the polynomial <code>p[1]*u^(n-1) + ... + p[n-1]*u + p[n]</code>, where <code>n</code> is the number of coefficients, from <code>u_low</code> to <code>u_high</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Keep <code>u_low</code> constant where the time derivative of the result is needed: <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp.integralValue_der\">integralValue_der</a> counts only the change of <code>u_high</code>.</li>
</ul>
</html>"));
end integralValue;
