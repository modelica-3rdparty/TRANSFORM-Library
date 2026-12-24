within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_exa "exa: [1e18] -> [1] | E -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e18;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix exa (E, 1e18) to the unit without it: <code>y = u*1e18</code>.</p>
</html>"));
end from_exa;
