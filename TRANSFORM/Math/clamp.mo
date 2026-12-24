within TRANSFORM.Math;
function clamp
  extends TRANSFORM.Icons.Function;
  import Modelica.Math;
  input Real x "Value";
  input Real min "Minimum value below which x val holds as x = min";
  input Real max "Maximum value above which x val holds as x = min";
  output Real y "Result";
algorithm
    if (x < min) then
        y :=min;
    elseif (x > max) then
        y :=max;
    else
      y :=x;
    end if;
   annotation (smoothOrder=1, Documentation(info="<html>
<p>Limits a value: <code>y = min</code> below <code>min</code>, <code>y = max</code> above <code>max</code> and <code>y = x</code> between them.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The result is only continuous: its slope jumps at both limits. For a smooth limit use functions such as <a href=\"modelica://TRANSFORM.Math.smoothMin_quadratic\">smoothMin_quadratic</a>.</li>
<li><code>min</code> must not be larger than <code>max</code>; the function does not check it.</li>
</ul>
</html>"));
end clamp;
