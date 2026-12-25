within TRANSFORM.Units.Conversions.Functions.MassFlowRate_kg_s;
function to_lbm_hr "Mass Flow Rate: [kg/s] -> [lbm/hr]"
  extends BaseClasses.to;
algorithm
  y :=Mass_kg.to_lbm(u)*3600;
  annotation (Documentation(info="<html>
<p>Converts a mass flow rate from kilograms per second to pounds per hour: <code>y = u*3600/0.453592</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end to_lbm_hr;
