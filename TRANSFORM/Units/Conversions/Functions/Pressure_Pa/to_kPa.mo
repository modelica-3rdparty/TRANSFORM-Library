within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function to_kPa "Pressure: [Pa] -> [kPa]"
  extends BaseClasses.to;
algorithm
  y := u/1e3;
  annotation (Documentation(info="<html>
<p>Converts a pressure from pascals to kilopascals: <code>y = u/1e3</code>.</p>
</html>"));
end to_kPa;
