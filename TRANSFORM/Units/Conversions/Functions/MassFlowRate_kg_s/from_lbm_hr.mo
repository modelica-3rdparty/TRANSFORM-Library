within TRANSFORM.Units.Conversions.Functions.MassFlowRate_kg_s;
function from_lbm_hr "Mass Flow Rate: [lbm/hr] -> [kg/s]"
  extends BaseClasses.from;
algorithm
  y :=Mass_kg.from_lbm(u)/3600;
  annotation (Documentation(info="<html>
<p>Converts a mass flow rate from pounds per hour to kilograms per second: <code>y = u*0.453592/3600</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end from_lbm_hr;
