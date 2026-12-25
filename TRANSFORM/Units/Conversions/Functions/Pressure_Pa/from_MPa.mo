within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function from_MPa "Pressure: [MPa] -> [Pa]"
  extends BaseClasses.from;
algorithm
  y := u*1e6;
  annotation (Documentation(info="<html>
<p>Converts a pressure from megapascals to pascals: <code>y = u*1e6</code>.</p>
</html>"));
end from_MPa;
