within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_zepto "zepto: [1] -> [1e-21] | - -> z"
  extends BaseClasses.to;
algorithm
  y := u/1e-21;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix zepto (z, 1e-21): <code>y = u*1e21</code>.</p>
</html>"));
end to_zepto;
