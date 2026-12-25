within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_mega "mega: [1e6] -> [1] | M -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e6;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix mega (M, 1e6) to the unit without it: <code>y = u*1e6</code>.</p>
</html>"));
end from_mega;
