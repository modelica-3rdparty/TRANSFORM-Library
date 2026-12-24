within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_femto "femto: [1e-15] -> [1] | f -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-15;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix femto (f, 1e-15) to the unit without it: <code>y = u*1e-15</code>.</p>
</html>"));
end from_femto;
