within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_pico "pico: [1e-12] -> [1] | p -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-12;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix pico (p, 1e-12) to the unit without it: <code>y = u*1e-12</code>.</p>
</html>"));
end from_pico;
