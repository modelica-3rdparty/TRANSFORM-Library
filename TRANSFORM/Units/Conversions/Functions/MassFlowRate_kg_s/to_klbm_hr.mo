within TRANSFORM.Units.Conversions.Functions.MassFlowRate_kg_s;
function to_klbm_hr "Mass Flow Rate: [kg/s] -> [klbm/hr]"
  extends BaseClasses.to;
algorithm
  y :=to_lbm_hr(u)/1000;
  annotation (Documentation(info="<html>
<p>Converts a mass flow rate from kilograms per second to thousands of pounds per hour: <code>y = u*3600/0.453592/1000</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end to_klbm_hr;
