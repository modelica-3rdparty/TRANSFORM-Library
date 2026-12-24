within TRANSFORM.Math;
function smoothMin_quadratic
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
  y :=min(x1,x2) - h^2/(4*k);
   annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth minimum of two values with a polynomial in the band <code>abs(x1 - x2) &lt; dx</code>, and the exact minimum outside it:</p>
<pre>y = min(x1, x2) - h^2/(4*dx),  h = max(dx - abs(x1 - x2), 0)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In the band the result is below both values, by at most <code>dx/4</code> where they are equal.</li>
<li>The first derivative is continuous, the second is not.</li>
</ul>
<h4>References</h4>
<p>[Quilez] Quilez, I. <i>Smooth minimum</i>, http://iquilezles.org/www/articles/smin/smin.htm.</p>
</html>"));
end smoothMin_quadratic;
