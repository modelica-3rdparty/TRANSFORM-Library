within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_yocto "yocto: [1e-24] -> [1] | y -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e-24;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix yocto (y, 1e-24) to the unit without it: <code>y = u*1e-24</code>.</p>
</html>"));
end from_yocto;
