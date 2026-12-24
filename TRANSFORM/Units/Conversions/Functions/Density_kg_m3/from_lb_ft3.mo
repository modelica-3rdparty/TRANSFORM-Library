within TRANSFORM.Units.Conversions.Functions.Density_kg_m3;
function from_lb_ft3 "Density: [lb/ft^3] -> [kg/m^3]"
  extends BaseClasses.from;
algorithm
  y := u*0.453592/(12^3*0.0254^3);
  annotation (Documentation(info="<html>
<p>Converts a density from pounds per cubic foot to kilograms per cubic meter: <code>y = u*0.453592/0.3048^3</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end from_lb_ft3;
