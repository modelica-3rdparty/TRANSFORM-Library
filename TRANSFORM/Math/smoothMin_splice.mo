within TRANSFORM.Math;
function smoothMin_splice
  "Once continuously differentiable approximation to the minimum function using a splice function"
  extends TRANSFORM.Icons.Function;
  input Real x1 "First argument";
  input Real x2 "Second argument";
  input Real dx "Width of transition interval";
  output Real y "Result";
algorithm
  y := spliceTanh(
       pos=x1, neg=x2, x=x2-x1, deltax=dx);
  annotation (smoothOrder=1,
Documentation(info="<html>
<p>Moves smoothly from one value to the other with <a href=\"modelica://TRANSFORM.Math.spliceTanh\">spliceTanh</a> where <code>abs(x1 - x2) &lt; dx</code>, and is the smaller value itself outside this band. The first derivative is continuous.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>In the band the result is a mean of both values, so it lies above the smaller one; where both are equal it is exact.</li>
</ul>
<p>Adapted from the Buildings library.</p>
</html>"));
end smoothMin_splice;
