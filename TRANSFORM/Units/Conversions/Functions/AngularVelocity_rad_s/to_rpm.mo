within TRANSFORM.Units.Conversions.Functions.AngularVelocity_rad_s;
function to_rpm "Angular Velocity: [rad/s] -> [rpm]"
  extends BaseClasses.from;
algorithm
  y := u/(2*Modelica.Constants.pi/60);
  annotation (Documentation(info="<html>
<p>Converts an angular velocity from radians per second to revolutions per minute: <code>y = u*60/(2*pi)</code>.</p>
</html>"));
end to_rpm;
