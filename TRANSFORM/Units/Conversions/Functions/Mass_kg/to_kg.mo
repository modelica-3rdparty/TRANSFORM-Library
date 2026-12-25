within TRANSFORM.Units.Conversions.Functions.Mass_kg;
function to_kg "Mass: [kg] -> [kg]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a mass in kilograms unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_kg;
