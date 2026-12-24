within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_femto "femto: [1] -> [1e-15] | - -> f"
  extends BaseClasses.to;
algorithm
  y := u/1e-15;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix femto (f, 1e-15): <code>y = u*1e15</code>.</p>
</html>"));
end to_femto;
