within TRANSFORM.Units.Conversions.Functions.Velocity_m_s;
function to_m_s "Velocity: [m/s] -> [m/s]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a velocity in meters per second unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_m_s;
