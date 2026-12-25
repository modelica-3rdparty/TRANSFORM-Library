within TRANSFORM.Math;
function spliceSigmoid "Smoothing algorithm using the sigmoid function"
  input Real pos "Result after transition point";
  input Real neg "Result before transition point";
  input Real x "Value of interest (e.g., x = val-x_t)";
  input Real k=100 "Transition region factor (larger #s increase slope steepness)";
  output Real y "Smoothed result";
protected
  Real sigmoid "Result of the sigmoid function";
algorithm
  sigmoid := 1/(1 + exp(-k*x));
  if sigmoid <= 0.000000001 then
    sigmoid :=0;
  elseif sigmoid >= 0.999999999 then
    sigmoid :=1;
  else
    sigmoid :=sigmoid;
  end if;
  y :=(1 - sigmoid)*neg + sigmoid*pos;
  annotation(smoothOrder=4, Documentation(info="<html>
<p>Smooth change from <code>neg</code> to <code>pos</code> around <code>x = 0</code> by the logistic function. <code>neg</code> and <code>pos</code> may depend on <code>x</code>, so two laws can be joined.</p>
<h4>Equations</h4>
<pre>y = neg + (pos - neg)/(1 + exp(-k*x))</pre>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/spliceSigmoid.jpg\" alt=\"Step from neg to pos around x, steeper for a larger k\"/></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The change goes from 10 % to 90 % between <code>x = -2.2/k</code> and <code>x = 2.2/k</code>. From <code>abs(x) = 20.7/k</code> on the result is exactly <code>neg</code> or <code>pos</code>.</li>
<li><code>k</code> has the inverse unit of <code>x</code>: set it for the size of <code>x</code>. For a step with a given width, use <a href=\"modelica://TRANSFORM.Math.spliceTanh\">spliceTanh</a>.</li>
</ul>
</html>"));
end spliceSigmoid;
