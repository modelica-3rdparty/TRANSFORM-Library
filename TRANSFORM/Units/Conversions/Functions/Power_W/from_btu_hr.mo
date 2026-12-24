within TRANSFORM.Units.Conversions.Functions.Power_W;
function from_btu_hr "Power: [btu(IT)/hr] -> [W]"
  extends BaseClasses.from;
algorithm
  y := u*1055.0558526/3600;
  annotation (Documentation(info="<html>
<p>Converts a power from Btu per hour to watts: <code>y = u*1055.0558526/3600</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end from_btu_hr;
