within TRANSFORM.Units.Conversions.Functions.Time_s;
function to_min "Time: [s] -> [min]"
  extends BaseClasses.to;
algorithm
  y := u/60;
  annotation (Documentation(info="<html>
<p>Converts a time from seconds to minutes: <code>y = u/60</code>.</p>
</html>"));
end to_min;
