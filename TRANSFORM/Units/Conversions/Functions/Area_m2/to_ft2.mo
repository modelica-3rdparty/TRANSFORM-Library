within TRANSFORM.Units.Conversions.Functions.Area_m2;
function to_ft2 "Area: [m2] -> [ft2]"
  extends BaseClasses.to;
algorithm
  y := u/(0.0254^2*12^2);
  annotation (Documentation(info="<html>
<p>Converts an area from square meters to square feet: <code>y = u/0.3048^2</code>.</p>
</html>"));
end to_ft2;
