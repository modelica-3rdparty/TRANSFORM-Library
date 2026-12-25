within TRANSFORM.Units.Conversions.Functions.Angle_rad;
function to_rad "Angle: [rad] -> [rad]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an angle in radians unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_rad;
