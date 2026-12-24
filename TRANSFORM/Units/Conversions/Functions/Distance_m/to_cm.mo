within TRANSFORM.Units.Conversions.Functions.Distance_m;
function to_cm "Distance: [m] -> [cm]"
  extends BaseClasses.to;
algorithm
  y := u*100;
  annotation (Documentation(info="<html>
<p>Converts a length from meters to centimeters: <code>y = u*100</code>.</p>
</html>"));
end to_cm;
