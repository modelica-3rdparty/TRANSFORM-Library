within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_deka "deka: [1] -> [1e1] | - -> da"
  extends BaseClasses.to;
algorithm
  y := u/1e1;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix deka (da, 1e1): <code>y = u*1e-1</code>.</p>
</html>"));
end to_deka;
