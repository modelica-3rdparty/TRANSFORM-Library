within TRANSFORM.Units.Conversions.Functions.Area_m2;
function to_m2 "Area: [m2] -> [m2]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an area in square meters unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_m2;
