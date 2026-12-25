within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_tera "tera: [1] -> [1e12] | - -> T"
extends BaseClasses.to;
algorithm
y := u/1e12;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix tera (T, 1e12): <code>y = u*1e-12</code>.</p>
</html>"));
end to_tera;
