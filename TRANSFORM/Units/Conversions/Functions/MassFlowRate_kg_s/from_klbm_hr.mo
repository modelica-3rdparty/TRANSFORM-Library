within TRANSFORM.Units.Conversions.Functions.MassFlowRate_kg_s;
function from_klbm_hr "Mass Flow Rate: [klbm/hr] -> [kg/s]"
  extends BaseClasses.from;
algorithm
  y := from_lbm_hr(u)*1000;
  annotation (Documentation(info="<html>
<p>Converts a mass flow rate from thousands of pounds per hour to kilograms per second: <code>y = u*1000*0.453592/3600</code>. The pound is the avoirdupois pound of 0.45359237 kg, rounded here to 0.453592 kg.</p>
</html>"));
end from_klbm_hr;
