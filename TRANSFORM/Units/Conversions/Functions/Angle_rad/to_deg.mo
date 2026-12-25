within TRANSFORM.Units.Conversions.Functions.Angle_rad;
function to_deg "Angle: [rad] -> [deg]"
  extends BaseClasses.to;
algorithm
  y := u*360/(2*Modelica.Constants.pi);
  annotation (Documentation(info="<html>
<p>Converts an angle from radians to degrees: <code>y = u*180/pi</code>.</p>
</html>"));
end to_deg;
