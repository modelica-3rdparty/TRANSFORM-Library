within TRANSFORM.Units.Conversions.Functions.MassFlowRate_kg_s;
function to_kg_s "Mass Flow Rate: [kg/s] -> [kg/s]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a mass flow rate in kilograms per second unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_kg_s;
