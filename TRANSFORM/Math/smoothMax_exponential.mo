within TRANSFORM.Math;
function smoothMax_exponential
  extends TRANSFORM.Icons.Function;
  import Modelica.Math;
  input Real x1 "First argument of smooth max operator";
  input Real x2 "Second argument of smooth max operator";
  input Real dx
  "Approximate difference between x1 and x2, below which regularization starts";
  output Real y "Result of smooth max operator";
protected
  Real k = 4/dx;
algorithm
   y := max(x1, x2) + Math.log(exp(k*(x1 - max(x1, x2))) + exp(k*(x2 - max(x1, x2))))/k;
   annotation (smoothOrder=2,derivative=smoothMax_exponential_der, Documentation(info="<html>
<p>Smooth maximum of two values after Kreisselmeier and Steinhauser:</p>
<pre>y = log(exp(k*x1) + exp(k*x2))/k,  k = 4/dx</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The result is always above the larger value: by <code>dx*log(2)/4</code> where both are equal, by 0.5 % of <code>dx</code> where they are <code>dx</code> apart, and by less beyond.</li>
</ul>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/smoothMax.jpg\" alt=\"Smooth maximum of two lines\"/></p>
<h4>Implementation</h4>
<p>The larger value is taken out of the exponents, so that large arguments do not overflow.</p>
<h4>References</h4>
<p>[Cook2010] Cook, J. D. <i>How to compute the soft maximum</i>, 2010, https://www.johndcook.com/blog/2010/01/20/how-to-compute-the-soft-maximum/.</p>
</html>"));
end smoothMax_exponential;
