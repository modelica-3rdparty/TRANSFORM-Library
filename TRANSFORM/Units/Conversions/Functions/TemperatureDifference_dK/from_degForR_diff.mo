within TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK;
function from_degForR_diff "Temperature Difference: [degF or degR] -> [K]"
  extends BaseClasses.from;
algorithm
  y := u*5/9;
  annotation (Documentation(info="<html>
<p>Converts a temperature difference from degrees Fahrenheit or Rankine to kelvins: <code>y = u*5/9</code>. A difference has no offset; for a temperature use <a href=\"modelica://TRANSFORM.Units.Conversions.Functions.Temperature_K\">Temperature_K</a>.</p>
</html>"),
    Inline=true,Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,
            -100},{100,100}})));
end from_degForR_diff;
