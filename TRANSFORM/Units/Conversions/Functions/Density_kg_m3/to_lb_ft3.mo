within TRANSFORM.Units.Conversions.Functions.Density_kg_m3;
function to_lb_ft3 "Density: [kg/m^3] -> [lb/ft^3]"
  extends BaseClasses.to;
algorithm
  y := u/0.453592*(12^3*0.0254^3);
  annotation (Documentation(info="<html>
<p>Converts a density from kilograms per cubic meter to pounds per cubic foot: <code>y = u*0.3048^3/0.453592</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end to_lb_ft3;
