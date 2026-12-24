within TRANSFORM.Units.Conversions.Functions.Temperature_K;
function from_K "Temperature: [K] -> [K]"
  extends BaseClasses.from;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a temperature in kelvins unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"),
    Inline=true,Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,
            -100},{100,100}})));
end from_K;
