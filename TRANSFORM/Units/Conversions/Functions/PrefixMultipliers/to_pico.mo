within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_pico "pico: [1] -> [1e-12] | - -> p"
  extends BaseClasses.to;
algorithm
  y := u/1e-12;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix pico (p, 1e-12): <code>y = u*1e12</code>.</p>
</html>"));
end to_pico;
