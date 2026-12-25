within TRANSFORM.Math;
function sigmoid "Logistic function, a smooth step from 0 to 1"
  input Real x "Value of interest (e.g., x = val-x_t)";
  input Real k "Transition region factor (larger value increases slope steepness)";
  output Real y "Sigmoid result";
algorithm
  y :=1/(1 + exp(-k*x));
  annotation (Documentation(info="<html>
<p>Logistic function, a smooth step from 0 to 1 that passes 0.5 at <code>x = 0</code>.</p>
<h4>Equations</h4>
<pre>y = 1/(1 + exp(-k*x))</pre>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/sigmoid.jpg\" alt=\"Step from 0 to 1 around x, steeper for a larger k\"/></p>
<h4>Assumptions and limits</h4>
<ul>
<li>It goes from 0.1 to 0.9 between <code>x = -2.2/k</code> and <code>x = 2.2/k</code>, and never fully reaches 0 or 1. <a href=\"modelica://TRANSFORM.Math.spliceSigmoid\">spliceSigmoid</a> ends the step.</li>
<li><code>k</code> has the inverse unit of <code>x</code>. A negative one gives a step from 1 to 0.</li>
</ul>
</html>"));
end sigmoid;
