within TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics;
function linear "Linear characteristic"
  extends baseFun;
algorithm
  rc := pos;
  annotation (Documentation(info="<html>
<p>The flow coefficient is in proportion to the opening:</p>
<pre>rc = pos</pre>
</html>"));
end linear;
