within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function from_degR "Temperature: [degR] -> [K]"
  extends BaseClasses.from;
algorithm
  y := u*5/9;
  annotation (Documentation(info="<html>
<p>Converts a temperature from degrees Rankine to kelvins: <code>y = u*5/9</code>.</p>
</html>"));
end from_degR;
