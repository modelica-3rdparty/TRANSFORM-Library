within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function to_MPa "Pressure: [Pa] -> [MPa]"
  extends BaseClasses.to;
algorithm
  y := u/1e6;
  annotation (Documentation(info="<html>
<p>Converts a pressure from pascals to megapascals: <code>y = u/1e6</code>.</p>
</html>"));
end to_MPa;
