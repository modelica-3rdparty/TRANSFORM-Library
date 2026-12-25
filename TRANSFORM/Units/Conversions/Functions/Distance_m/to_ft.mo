within TRANSFORM.Units.Conversions.Functions.Distance_m;
function to_ft "Distance: [m] -> [ft]"
  extends BaseClasses.to;
algorithm
  y := u/(12*0.0254);
  annotation (Documentation(info="<html>
<p>Converts a length from meters to feet: <code>y = u/0.3048</code>.</p>
</html>"));
end to_ft;
