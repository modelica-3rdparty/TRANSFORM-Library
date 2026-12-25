within TRANSFORM.Units.Conversions.Functions.Angle_rad;
function from_deg "Angle: [deg] -> [rad]"
  extends BaseClasses.from;
algorithm
  y := u*2*Modelica.Constants.pi/360;
  annotation (Documentation(info="<html>
<p>Converts an angle from degrees to radians: <code>y = u*pi/180</code>.</p>
</html>"));
end from_deg;
