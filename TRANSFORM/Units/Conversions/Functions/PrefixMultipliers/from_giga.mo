within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_giga "giga: [1e9] -> [1] | G -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e9;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix giga (G, 1e9) to the unit without it: <code>y = u*1e9</code>.</p>
</html>"));
end from_giga;
