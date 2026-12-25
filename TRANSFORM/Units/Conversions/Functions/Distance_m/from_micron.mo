within TRANSFORM.Units.Conversions.Functions.Distance_m;
function from_micron "Distance: [micron] -> [m]"
  extends BaseClasses.from;
algorithm
  y := u*1e-6;
  annotation (Documentation(info="<html>
<p>Converts a length from microns (micrometers) to meters: <code>y = u*1e-6</code>.</p>
</html>"));
end from_micron;
