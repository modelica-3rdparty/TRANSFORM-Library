within TRANSFORM.Units.Conversions.Functions.PrefixMultipliers;
function from_hecto "hecto: [1e2] -> [1] | h -> -"
  extends BaseClasses.from;
algorithm
  y := u*1e2;
  annotation (Documentation(info="<html>
<p>Converts a value in a unit with the prefix hecto (h, 1e2) to the unit without it: <code>y = u*1e2</code>.</p>
</html>"));
end from_hecto;
