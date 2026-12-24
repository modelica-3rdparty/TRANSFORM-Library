within TRANSFORM.Units.Conversions.Functions.Distance_m;
function from_m "Distance: [m] -> [m]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a length in meters unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_m;
