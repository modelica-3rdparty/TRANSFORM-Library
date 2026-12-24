within TRANSFORM.Units.Conversions.Functions.VolumeFlowRate_m3_s;
function to_gpm "Volume Flow Rate: [m^3/s] -> [gpm](US)"
  extends BaseClasses.to;
algorithm
  y := u*(264.172052*60);
  annotation (Documentation(info="<html>
<p>Converts a volume flow rate from cubic meters per second to gallons per minute: <code>y = u*264.172052*60</code>. The gallon is the US liquid gallon of 231 cubic inches, not the imperial gallon.</p>
</html>"));
end to_gpm;
