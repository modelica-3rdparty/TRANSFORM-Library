within TRANSFORM.Units.Conversions.Functions.TemperatureDifference_dK;
function to_degCorK_diff "Temperature Difference: [K] -> [degC or K]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a temperature difference in kelvins or degrees Celsius unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_degCorK_diff;
