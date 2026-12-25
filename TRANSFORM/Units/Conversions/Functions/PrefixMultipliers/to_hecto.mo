within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function to_hecto "hecto: [1] -> [1e2] | - -> h"
  extends BaseClasses.to;
algorithm
  y := u/1e2;
  annotation (Documentation(info="<html>
<p>Converts a value to the unit with the prefix hecto (h, 1e2): <code>y = u*1e-2</code>.</p>
</html>"));
end to_hecto;
