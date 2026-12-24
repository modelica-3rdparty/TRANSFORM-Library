within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_milli "milli: [1] -> [1e-3] | - -> m"
  extends BaseClasses.to;
algorithm
  y := u/1e-3;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix milli (m, 1e-3): <code>y = u*1e3</code>.</p>
</html>"));
end to_milli;
