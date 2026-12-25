within TRANSFORM.Units.Conversions.Functions.SpecificEnergy_J_kg;
function from_J_kg "Specific Energy: [J/kg] -> [J/kg]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a specific energy in joules per kilogram unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_J_kg;
