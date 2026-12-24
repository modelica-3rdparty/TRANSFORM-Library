within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_zetta "zetta: [1e21] -> [1] | Z -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e21;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix zetta (Z, 1e21) to the unit without it: <code>y = u*1e21</code>.</p>
</html>"));
end from_zetta;
