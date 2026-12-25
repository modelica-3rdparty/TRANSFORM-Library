within TRANSFORM.Units.Conversions.Functions.AngularVelocity_rad_s;
function to_rad_s "Angular Velocity: [rad/s] -> [rad/s]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an angular velocity in radians per second unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_rad_s;
