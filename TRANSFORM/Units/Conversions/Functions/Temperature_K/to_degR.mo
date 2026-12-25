within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function to_degR "Temperature: [K] -> [degR]"
  extends BaseClasses.to;
algorithm
  y := u*9/5;
  annotation (Documentation(info="<html>
<p>Converts a temperature from kelvins to degrees Rankine: <code>y = u*9/5</code>.</p>
</html>"));
end to_degR;
