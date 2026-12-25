within TRANSFORM.Units.Conversions.Functions.Density_kg_m3;
function to_kg_m3 "Density: [kg/m^3] -> [kg/m^3]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a density in kilograms per cubic meter unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_kg_m3;
