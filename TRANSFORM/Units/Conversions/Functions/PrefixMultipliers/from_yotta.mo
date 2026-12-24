within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_yotta "yotta: [1e24] -> [1] | Y -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e24;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix yotta (Y, 1e24) to the unit without it: <code>y = u*1e24</code>.</p>
</html>"));
end from_yotta;
