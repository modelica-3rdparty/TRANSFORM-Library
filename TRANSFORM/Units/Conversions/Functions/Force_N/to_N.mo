within TRANSFORM.Units.Conversions.Functions.Force_N;
function to_N "Force: [N] -> [N]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a force in newtons unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_N;
