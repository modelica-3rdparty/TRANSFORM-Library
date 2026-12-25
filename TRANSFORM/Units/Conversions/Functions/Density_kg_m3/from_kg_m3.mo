within TRANSFORM.Units.Conversions.Functions.Density_kg_m3;
function from_kg_m3 "Density: [kg/m^3] -> [kg/m^3]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a density in kilograms per cubic meter unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_kg_m3;
