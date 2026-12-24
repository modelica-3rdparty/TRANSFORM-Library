within TRANSFORM.Units.Conversions.Functions.Time_s;
function from_yr "Time: [year] -> [s]"
  extends BaseClasses.from;
algorithm
  y := u*60*60*24*365;
  annotation (Documentation(info="<html>
<p>Converts a time from years to seconds: <code>y = u*365*86400</code>. The year has 365 days, without leap days.</p>
</html>"));
end from_yr;
