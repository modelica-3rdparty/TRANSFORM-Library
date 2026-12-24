within TRANSFORM.Units.Conversions.Functions.VolumeFlowRate_m3_s;
function to_ft3_min "Volume Flow Rate: [m^3/s] -> [ft^3/min]"
  extends BaseClasses.from;
algorithm
    y := u/(12*0.0254*12*0.0254*12*0.0254)*60;
  annotation (Documentation(info="<html>
<p>Converts a volume flow rate from cubic meters per second to cubic feet per minute: <code>y = u*60/0.3048^3</code>.</p>
</html>"));
end to_ft3_min;
