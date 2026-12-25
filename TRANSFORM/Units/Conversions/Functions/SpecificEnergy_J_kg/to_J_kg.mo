within TRANSFORM.Units.Conversions.Functions.SpecificEnergy_J_kg;
function to_J_kg "Specific Energy: [J/kg] -> [J/kg]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a specific energy in joules per kilogram unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_J_kg;
