within TRANSFORM.Units.Conversions.Functions.Velocity_m_s;
function to_ft_s "Velocity: [m/s] -> [ft/s]"
  extends BaseClasses.to;
algorithm
  y := u/12/0.0254;
  annotation (Documentation(info="<html>
<p>Converts a velocity from meters per second to feet per second: <code>y = u/0.3048</code>.</p>
</html>"));
end to_ft_s;
