within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_mega "mega: [1] -> [1e6] | - -> M"
extends BaseClasses.to;
algorithm
y := u/1e6;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix mega (M, 1e6): <code>y = u*1e-6</code>.</p>
</html>"));
end to_mega;
