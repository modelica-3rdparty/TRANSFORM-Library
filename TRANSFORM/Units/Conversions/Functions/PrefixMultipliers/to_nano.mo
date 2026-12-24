within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_nano "nano: [1] -> [1e-9] | - -> n"
  extends BaseClasses.to;
algorithm
  y := u/1e-9;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix nano (n, 1e-9): <code>y = u*1e9</code>.</p>
</html>"));
end to_nano;
