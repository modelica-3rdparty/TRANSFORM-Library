within TRANSFORM.Math;
function smoothMin_cubic
  extends TRANSFORM.Icons.Function;
  import Modelica.Math;
  input Real x1 "First argument of smooth operator";
  input Real x2 "Second argument of smooth operator";
  input Real dx
  "Approximate difference between x1 and x2, below which regularization starts";
  output Real y "Result of smooth operator";
protected
  Real k = dx;
  Real h;
algorithm
  h :=max(k - abs(x1 - x2), 0);
  y :=min(x1,x2) - h^3/(6*k^2);
   annotation (smoothOrder=2, Documentation(info="<html>
<p>Smooth minimum of two values with a polynomial in the band <code>abs(x1 - x2) &lt; dx</code>, and the exact minimum outside it:</p>
<pre>y = min(x1, x2) - h^3/(6*dx^2),  h = max(dx - abs(x1 - x2), 0)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In the band the result is below both values, by at most <code>dx/6</code> where they are equal.</li>
<li>The first two derivatives are continuous, the third is not.</li>
</ul>
<h4>References</h4>
<p>[Quilez] Quilez, I. <i>Smooth minimum</i>, http://iquilezles.org/www/articles/smin/smin.htm.</p>
</html>"));
end smoothMin_cubic;
