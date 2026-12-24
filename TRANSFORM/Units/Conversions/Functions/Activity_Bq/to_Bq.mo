within TRANSFORM.Units.Conversions.Functions.Activity_Bq;
function to_Bq "Activity: [Bq] -> [Bq]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns an activity in becquerels unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_Bq;
