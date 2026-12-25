within TRANSFORM.Units.Conversions.Functions.Velocity_m_s;
function from_ft_s "Velocity: [ft/s] -> [m/s]"
  extends BaseClasses.from;
algorithm
  y := u*12*0.0254;
  annotation (Documentation(info="<html>
<p>Converts a velocity from feet per second to meters per second: <code>y = u*0.3048</code>.</p>
</html>"));
end from_ft_s;
