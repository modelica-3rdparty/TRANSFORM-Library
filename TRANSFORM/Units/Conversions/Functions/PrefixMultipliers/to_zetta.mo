within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_zetta "zetta: [1] -> [1e21] | - -> Z"
extends BaseClasses.to;
algorithm
y := u/1e21;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix zetta (Z, 1e21): <code>y = u*1e-21</code>.</p>
</html>"));
end to_zetta;
