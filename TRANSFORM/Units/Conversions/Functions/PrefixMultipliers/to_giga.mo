within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_giga "giga: [1] -> [1e9] | - -> G"
extends BaseClasses.to;
algorithm
y := u/1e9;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix giga (G, 1e9): <code>y = u*1e-9</code>.</p>
</html>"));
end to_giga;
