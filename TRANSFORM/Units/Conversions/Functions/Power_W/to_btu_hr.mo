within TRANSFORM.Units.Conversions.Functions.Power_W;
function to_btu_hr "Power: [W] -> [btu(IT)/hr]"
  extends BaseClasses.to;
algorithm
  y := u/1055.0558526*3600;
  annotation (Documentation(info="<html>
<p>Converts a power from watts to Btu per hour: <code>y = u*3600/1055.0558526</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end to_btu_hr;
