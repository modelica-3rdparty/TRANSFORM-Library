within TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics;
function quadratic "Quadratic characteristic"
  extends baseFun;
algorithm
  rc := pos*pos;
  annotation (Documentation(info="<html>
<p>The flow coefficient grows with the square of the opening, so the valve is finer near the closed position than a linear one:</p>
<pre>rc = pos^2</pre>
</html>"));
end quadratic;
