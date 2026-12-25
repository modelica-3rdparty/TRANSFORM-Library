within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_exa "exa: [1] -> [1e18] | - -> E"
extends BaseClasses.to;
algorithm
y := u/1e18;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix exa (E, 1e18): <code>y = u*1e-18</code>.</p>
</html>"));
end to_exa;
