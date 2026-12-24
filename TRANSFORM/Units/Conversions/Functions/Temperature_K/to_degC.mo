within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function to_degC "Temperature: [K] -> [degC]"
  extends BaseClasses.to;
algorithm
  y := u - 273.15;
  annotation (Documentation(info="<html>
<p>Converts a temperature from kelvins to degrees Celsius: <code>y = u - 273.15</code>. For a difference of two temperatures use <a href=\"modelica://TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK\">TemperatureDifference_dK</a>.</p>
</html>"));
end to_degC;
