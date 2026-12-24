within TRANSFORM.Math;
function regRoot_cinterp_der "Derivative of regRoot_cinterp"
  extends TRANSFORM.Icons.Function;
  input Real x "Root argument";
  input Real deltax=0.01 "Interpolation interval near 0";
  input Real dx "Derivative of argument";
  output Real dy "Derivative of root";
protected
  Real C3;
  Real C1;
  Real deltax2;
  Real deltax_abs;
  Real sqrtdeltax;
algorithm
  // the derivative function here assumes that delta_x is constant
  deltax_abs := abs(deltax);
  if (x > deltax_abs) then
    // dy := -dx/(2*sqrt(x));
    dy := 1/2.*x^(-1/2)*dx;
  elseif (x < -deltax_abs) then
    //dy := -dx/(2*sqrt(-x));
    dy := 1/2.*(-x)^(-1/2)*dx;
  else
    deltax2 := deltax_abs*deltax_abs;
    sqrtdeltax := sqrt(deltax_abs);
    C3 := -0.25/(sqrtdeltax*deltax2);
    C1 := 0.5/sqrtdeltax - 3.0*C3*deltax2;
    dy := dx*(C1 + 3*C3*x*x);
  end if;
  annotation (Documentation(info="<html>
<p>Derivative of <a href=\"modelica://TRANSFORM.Math.regRoot_cinterp\">regRoot_cinterp</a>, which the tool uses when it differentiates that function. <code>dx</code> is the derivative of <code>x</code>.</p>
<h4>Equations</h4>
<pre>dy = dx/(2*sqrt(abs(x)))   for abs(x) &gt; deltax</pre>
<p>Between <code>-deltax</code> and <code>deltax</code> it is the derivative of the cubic, at zero <code>1.25*dx/sqrt(deltax)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>deltax</code> must be constant in time.</li>
</ul>
</html>"));
end regRoot_cinterp_der;
