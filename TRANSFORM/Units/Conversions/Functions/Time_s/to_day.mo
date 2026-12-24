within TRANSFORM.Units.Conversions.Functions.Time_s;
function to_day "Time: [s] -> [day]"
  extends BaseClasses.to;
algorithm
  y := u/(60*60*24);
  annotation (Documentation(info="<html>
<p>Converts a time from seconds to days: <code>y = u/86400</code>.</p>
</html>"));
end to_day;
