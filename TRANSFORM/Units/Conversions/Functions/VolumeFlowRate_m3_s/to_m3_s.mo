within TRANSFORM.Units.Conversions.Functions.VolumeFlowRate_m3_s;
function to_m3_s "Volume Flow Rate: [m^3/s] -> [m^3/s]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a volume flow rate in cubic meters per second unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_m3_s;
