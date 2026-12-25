within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_atto "atto: [1e-18] -> [1] | a -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-18;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix atto (a, 1e-18) to the unit without it: <code>y = u*1e-18</code>.</p>
</html>"));
end from_atto;
