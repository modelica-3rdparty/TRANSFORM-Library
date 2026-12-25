within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function to_K "Temperature: [K] -> [K]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a temperature in kelvins unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_K;
