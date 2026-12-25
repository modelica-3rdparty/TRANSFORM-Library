within TRANSFORM.Units.Conversions.Functions.Power_W;
function from_W "Power: [W] -> [W]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a power in watts unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_W;
