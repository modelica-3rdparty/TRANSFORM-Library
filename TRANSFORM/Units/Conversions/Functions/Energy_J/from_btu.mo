within TRANSFORM.Units.Conversions.Functions.Energy_J;
function from_btu "Energy: [btu(IT)] -> [J]"
  extends BaseClasses.from;
algorithm
  y := u*1055.0558526;
  annotation (Documentation(info="<html>
<p>Converts an energy from British thermal units to joules: <code>y = u*1055.0558526</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end from_btu;
