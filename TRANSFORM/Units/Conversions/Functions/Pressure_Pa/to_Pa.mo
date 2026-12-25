within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function to_Pa "Pressure: [Pa] -> [Pa]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a pressure in pascals unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_Pa;
