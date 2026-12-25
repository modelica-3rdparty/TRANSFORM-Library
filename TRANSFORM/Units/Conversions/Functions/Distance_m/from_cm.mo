within TRANSFORM.Units.Conversions.Functions.Distance_m;
function from_cm "Distance: [cm] -> [m]"
  extends BaseClasses.from;
algorithm
  y := u/100;
  annotation (Documentation(info="<html>
<p>Converts a length from centimeters to meters: <code>y = u/100</code>.</p>
</html>"));
end from_cm;
