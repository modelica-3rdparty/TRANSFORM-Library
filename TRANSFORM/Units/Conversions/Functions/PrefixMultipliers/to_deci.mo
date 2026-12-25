within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_deci "deci: [1] -> [1e-1] | - -> d"
  extends BaseClasses.to;
algorithm
  y := u/1e-1;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix deci (d, 1e-1): <code>y = u*1e1</code>.</p>
</html>"));
end to_deci;
