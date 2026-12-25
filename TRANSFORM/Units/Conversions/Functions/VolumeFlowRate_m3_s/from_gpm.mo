within TRANSFORM.Units.Conversions.Functions.VolumeFlowRate_m3_s;
function from_gpm "Volume Flow Rate: [gpm](US) -> [m^3/s]"
  extends BaseClasses.from;
algorithm
  y := u/(264.172052*60);
  annotation (Documentation(info="<html>
<p>Converts a volume flow rate from gallons per minute to cubic meters per second: <code>y = u/(264.172052*60)</code>. The gallon is the US liquid gallon of 231 cubic inches, not the imperial gallon.</p>
</html>"));
end from_gpm;
