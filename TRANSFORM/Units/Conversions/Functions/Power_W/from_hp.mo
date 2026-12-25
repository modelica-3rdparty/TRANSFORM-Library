within TRANSFORM.Units.Conversions.Functions.Power_W;
function from_hp "Power: [hp] -> [W]"
  extends BaseClasses.from;
algorithm
  y := u*745.7;
  annotation (Documentation(info="<html>
<p>Converts a power from horsepower to watts: <code>y = u*745.7</code>. This is the mechanical horsepower of 550 foot pounds-force per second (745.69987 W), not the metric (735.5 W) or the electric one (746 W).</p>
</html>"));
end from_hp;
