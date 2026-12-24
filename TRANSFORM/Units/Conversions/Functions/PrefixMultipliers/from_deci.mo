within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_deci "deci: [1e-1] -> [1] | d -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-1;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix deci (d, 1e-1) to the unit without it: <code>y = u*1e-1</code>.</p>
</html>"));
end from_deci;
