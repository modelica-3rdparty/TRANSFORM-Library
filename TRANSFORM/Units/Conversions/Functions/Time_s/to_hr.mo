within TRANSFORM.Units.Conversions.Functions.Time_s;
function to_hr "Time: [s] -> [hr]"
  extends BaseClasses.to;
algorithm
  y := u/(60*60);
  annotation (Documentation(info="<html>
<p>Converts a time from seconds to hours: <code>y = u/3600</code>.</p>
</html>"));
end to_hr;
