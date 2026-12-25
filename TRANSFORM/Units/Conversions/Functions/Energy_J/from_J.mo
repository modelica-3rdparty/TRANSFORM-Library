within TRANSFORM.Units.Conversions.Functions.Energy_J;
function from_J "Energy: [J] -> [J]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an energy in joules unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_J;
