within TRANSFORM.Units.Conversions.Functions.Distance_m;
function to_in "Distance: [m] -> [in]"
  extends BaseClasses.to;
algorithm
  y := u/0.0254;
  annotation (Documentation(info="<html>
<p>Converts a length from meters to inches: <code>y = u/0.0254</code>.</p>
</html>"));
end to_in;
