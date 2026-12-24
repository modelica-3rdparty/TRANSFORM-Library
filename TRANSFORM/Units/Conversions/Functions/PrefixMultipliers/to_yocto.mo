within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_yocto "yocto: [1] -> [1e-24] | - -> y"
  extends BaseClasses.to;
algorithm
  y := u/1e-24;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix yocto (y, 1e-24): <code>y = u*1e24</code>.</p>
</html>"));
end to_yocto;
