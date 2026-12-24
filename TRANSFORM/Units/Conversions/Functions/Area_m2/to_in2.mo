within TRANSFORM.Units.Conversions.Functions.Area_m2;
function to_in2 "Area: [m2] -> [in2]"
  extends BaseClasses.to;
algorithm
  y := u/(0.0254^2);
  annotation (Documentation(info="<html>
<p>Converts an area from square meters to square inches: <code>y = u/0.0254^2</code>.</p>
</html>"));
end to_in2;
