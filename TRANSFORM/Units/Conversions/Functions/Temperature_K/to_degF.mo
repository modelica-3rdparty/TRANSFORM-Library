within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function to_degF "Temperature: [K] -> [degF]"
  extends BaseClasses.to;
algorithm
  y := u*9/5 - 459.67;
  annotation (Documentation(info="<html>
<p>Converts a temperature from kelvins to degrees Fahrenheit: <code>y = u*9/5 - 459.67</code>. For a difference of two temperatures use <a href=\"modelica://TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK\">TemperatureDifference_dK</a>.</p>
</html>"));
end to_degF;
