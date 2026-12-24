within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_yotta "yotta: [1] -> [1e24] | - -> Y"
extends BaseClasses.to;
algorithm
y := u/1e24;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix yotta (Y, 1e24): <code>y = u*1e-24</code>.</p>
</html>"));
end to_yotta;
