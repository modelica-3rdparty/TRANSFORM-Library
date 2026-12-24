within TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK;
function from_J_kgK
  "Specific Heat Capacity: [J/(kg*K)] -> [J/(kg*K)]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a specific heat capacity or specific entropy in J/(kg.K) unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_J_kgK;
