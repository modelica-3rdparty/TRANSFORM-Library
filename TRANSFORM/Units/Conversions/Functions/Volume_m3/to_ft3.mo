within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function to_ft3 "Volume: [m3] -> [ft3]"
  extends BaseClasses.to;
algorithm
  y := u/(12*0.0254*12*0.0254*12*0.0254);
  annotation (Documentation(info="<html>
<p>Converts a volume from cubic meters to cubic feet: <code>y = u/0.3048^3</code>.</p>
</html>"));
end to_ft3;
