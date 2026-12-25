within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_micro "micro: [1e-6] -> [1] | mu -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-6;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix micro (&mu;, 1e-6) to the unit without it: <code>y = u*1e-6</code>.</p>
</html>"));
end from_micro;
