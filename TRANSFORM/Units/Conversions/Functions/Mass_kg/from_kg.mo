within TRANSFORM.Units.Conversions.Functions.Mass_kg;
function from_kg "Mass: [kg] -> [kg]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a mass in kilograms unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_kg;
