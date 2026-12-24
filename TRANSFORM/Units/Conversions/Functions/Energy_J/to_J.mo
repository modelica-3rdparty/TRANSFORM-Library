within TRANSFORM.Units.Conversions.Functions.Energy_J;
function to_J "Energy: [J] -> [J]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an energy in joules unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_J;
