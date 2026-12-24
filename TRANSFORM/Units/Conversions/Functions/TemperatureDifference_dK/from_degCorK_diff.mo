within TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK;
function from_degCorK_diff
  "Temperature Difference: [degC or K] -> [K]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a temperature difference in kelvins or degrees Celsius unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"),
    Inline=true,Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,
            -100},{100,100}})));
end from_degCorK_diff;
