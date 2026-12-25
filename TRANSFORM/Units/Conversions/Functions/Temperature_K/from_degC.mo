within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function from_degC "Temperature: [degC] -> [K]"
  extends BaseClasses.from;
algorithm
  y := u + 273.15;
  annotation (Documentation(info="<html>
<p>Converts a temperature from degrees Celsius to kelvins: <code>y = u + 273.15</code>. For a difference of two temperatures use <a href=\"modelica://TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK\">TemperatureDifference_dK</a>.</p>
</html>"),
    Inline=true,Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,
            -100},{100,100}})));
end from_degC;
