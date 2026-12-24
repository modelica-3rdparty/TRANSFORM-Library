within TRANSFORM.Units.Conversions.Functions.Density_kg_m3;
function from_g_cm3 "Density: [g/cm^3] -> [kg/m^3]"
  extends BaseClasses.from;
algorithm
  y := u*1000;
  annotation (Documentation(info="<html>
<p>Converts a density from grams per cubic centimeter to kilograms per cubic meter: <code>y = u*1000</code>.</p>
</html>"));
end from_g_cm3;
