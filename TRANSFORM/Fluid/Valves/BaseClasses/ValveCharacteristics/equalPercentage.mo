within TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics;
function equalPercentage "Equal percentage characteristic"
  extends baseFun;
  input Real rangeability = 20 "Rangeability" annotation(Dialog);
  input Real delta = 0.01 "Opening below which the valve closes linearly" annotation(Dialog);
algorithm
  rc := if pos > delta then rangeability^(pos-1) else
          pos/delta*rangeability^(delta-1);
  annotation (Documentation(info="<html>
<p>The relative change of the flow coefficient is in proportion to the change of the opening: <code>d(rc)/rc = k*d(pos)</code>. The constant <code>k</code> follows from the rangeability, the ratio between the maximum and the minimum useful flow coefficient: <code>rangeability = exp(k) = rc(1)/rc(0)</code>. This curve does not close at <code>pos = 0</code>; the function therefore closes linearly below <code>delta</code>.</p>
</html>"));
end equalPercentage;
