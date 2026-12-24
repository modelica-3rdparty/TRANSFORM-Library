within TRANSFORM.Units.Conversions.Functions.Mass_kg;
function from_lbm "Mass: [lbm] -> [kg]"
  extends BaseClasses.from;
algorithm
  y := u*0.453592;
  annotation (Documentation(info="<html>
<p>Converts a mass from pounds to kilograms: <code>y = u*0.453592</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end from_lbm;
