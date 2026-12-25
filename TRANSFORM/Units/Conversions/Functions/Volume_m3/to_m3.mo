within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function to_m3 "Volume: [m3] -> [m3]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a volume in cubic meters unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_m3;
