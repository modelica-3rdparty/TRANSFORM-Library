within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_micro "micro: [1] -> [1e-6] | - -> mu"
  extends BaseClasses.to;
algorithm
  y := u/1e-6;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix micro (&mu;, 1e-6): <code>y = u*1e6</code>.</p>
</html>"));
end to_micro;
