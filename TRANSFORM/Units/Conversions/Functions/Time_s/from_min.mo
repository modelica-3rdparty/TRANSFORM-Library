within TRANSFORM.Units.Conversions.Functions.Time_s;
function from_min "Time: [min] -> [s]"
  extends BaseClasses.from;
algorithm
  y := u*60;
  annotation (Documentation(info="<html>
<p>Converts a time from minutes to seconds: <code>y = u*60</code>.</p>
</html>"));
end from_min;
