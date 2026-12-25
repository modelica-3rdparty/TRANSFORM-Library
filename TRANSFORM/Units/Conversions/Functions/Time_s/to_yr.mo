within TRANSFORM.Units.Conversions.Functions.Time_s;
function to_yr "Time: [s] -> [year]"
  extends BaseClasses.to;
algorithm
  y := u/(60*60*24*365);
  annotation (Documentation(info="<html>
<p>Converts a time from seconds to years: <code>y = u/(365*86400)</code>. The year has 365 days, without leap days.</p>
</html>"));
end to_yr;
