within TRANSFORM.Units.Conversions.Functions.Energy_J;
function to_btu "Energy: [J] -> [btu(IT)]"
  extends BaseClasses.to;
algorithm
  y := u*1/1055.0558526;
  annotation (Documentation(info="<html>
<p>Converts an energy from joules to British thermal units: <code>y = u/1055.0558526</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end to_btu;
