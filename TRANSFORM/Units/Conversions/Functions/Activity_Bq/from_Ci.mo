within TRANSFORM.Units.Conversions.Functions.Activity_Bq;
function from_Ci "Activity: [Ci] -> [Bq]"
  extends BaseClasses.from;
algorithm
  y := u*3.7e10;
  annotation (Documentation(info="<html>
<p>Converts an activity from curies to becquerels: <code>y = u*3.7e10</code>.</p>
</html>"));
end from_Ci;
