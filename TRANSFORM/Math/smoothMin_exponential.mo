within TRANSFORM.Math;
function smoothMin_exponential
  extends TRANSFORM.Icons.Function;
  import Modelica.Math;
  input Real x1 "First argument of smooth operator";
  input Real x2 "Second argument of smooth operator";
  input Real dx
    "Approximate difference between x1 and x2, below which regularization starts";
  output Real y "Result of smooth operator";
protected
  Real k=4/dx;
algorithm
  // Original form
  //   y :=-log(exp(-k*min(x1, x2)) + exp(-k*max(x1, x2)))/k;
  y := min(x1, x2) - log(exp(-k*(x1 - min(x1, x2))) + exp(-k*(x2 - min(x1, x2))))/k;
  annotation (smoothOrder=4, Documentation(info="<html>
<p>Smooth minimum of two values with exponential functions:</p>
<pre>y = -log(exp(-k*x1) + exp(-k*x2))/k,  k = 4/dx</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The result is always below the smaller value: by <code>dx*log(2)/4</code> where both are equal, by 0.5 % of <code>dx</code> where they are <code>dx</code> apart, and by less beyond. To have the smaller value itself outside a band, use <a href=\"modelica://TRANSFORM.Math.smoothMin_cubic\">smoothMin_cubic</a>.</li>
</ul>
<h4>Implementation</h4>
<p>The smaller value is taken out of the exponents, so that large arguments do not overflow.</p>
<h4>References</h4>
<p>[Quilez] Quilez, I. <i>Smooth minimum</i>, http://iquilezles.org/www/articles/smin/smin.htm.</p>
<p>[Cook2010] Cook, J. D. <i>How to compute the soft maximum</i>, 2010, https://www.johndcook.com/blog/2010/01/20/how-to-compute-the-soft-maximum/.</p>
</html>"));
end smoothMin_exponential;
