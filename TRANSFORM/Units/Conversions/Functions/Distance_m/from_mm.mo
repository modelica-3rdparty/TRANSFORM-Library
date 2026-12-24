within TRANSFORM.Units.Conversions.Functions.Distance_m;
function from_mm "Distance: [mm] -> [m]"
  extends BaseClasses.from;
algorithm
  y := u/1000;
  annotation (Documentation(info="<html>
<p>Converts a length from millimeters to meters: <code>y = u/1000</code>.</p>
</html>"));
end from_mm;
