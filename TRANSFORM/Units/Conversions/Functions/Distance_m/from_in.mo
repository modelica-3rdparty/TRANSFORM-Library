within TRANSFORM.Units.Conversions.Functions.Distance_m;
function from_in "Distance: [in] -> [m]"
  extends BaseClasses.from;
algorithm
  y := u*0.0254;
  annotation (Documentation(info="<html>
<p>Converts a length from inches to meters: <code>y = u*0.0254</code>.</p>
</html>"));
end from_in;
