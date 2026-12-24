within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function from_ft3 "Volume: [ft3] -> [m3]"
  extends BaseClasses.from;
algorithm
  y := u*12*0.0254*12*0.0254*12*0.0254;
  annotation (Documentation(info="<html>
<p>Converts a volume from cubic feet to cubic meters: <code>y = u*0.3048^3</code>.</p>
</html>"));
end from_ft3;
