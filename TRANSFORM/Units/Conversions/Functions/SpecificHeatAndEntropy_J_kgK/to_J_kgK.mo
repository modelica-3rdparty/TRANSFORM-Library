within TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK;
function to_J_kgK "Specific Heat Capacity: [J/(kg*K)] -> [J/(kg*K)]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a specific heat capacity or specific entropy in J/(kg.K) unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_J_kgK;
