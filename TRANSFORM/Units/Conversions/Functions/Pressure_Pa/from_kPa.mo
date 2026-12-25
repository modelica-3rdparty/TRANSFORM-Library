within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function from_kPa "Pressure: [kPa] -> [Pa]"
  extends BaseClasses.from;
algorithm
  y := u*1e3;
  annotation (Documentation(info="<html>
<p>Converts a pressure from kilopascals to pascals: <code>y = u*1e3</code>.</p>
</html>"));
end from_kPa;
