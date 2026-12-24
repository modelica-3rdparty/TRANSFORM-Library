within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_nano "nano: [1e-9] -> [1] | n -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-9;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix nano (n, 1e-9) to the unit without it: <code>y = u*1e-9</code>.</p>
</html>"));
end from_nano;
