within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_atto "atto: [1] -> [1e-18] | - -> a"
  extends BaseClasses.to;
algorithm
  y := u/1e-18;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix atto (a, 1e-18): <code>y = u*1e18</code>.</p>
</html>"));
end to_atto;
