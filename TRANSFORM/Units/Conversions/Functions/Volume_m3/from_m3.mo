within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function from_m3 "Volume: [m3] -> [m3]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a volume in cubic meters unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end from_m3;
