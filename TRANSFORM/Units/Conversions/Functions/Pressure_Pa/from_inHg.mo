within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function from_inHg "Pressure: [inHg] -> [Pa]"
  extends BaseClasses.from;
algorithm
  y := u*3386.389;
  annotation (Documentation(info="<html>
<p>Converts a pressure from inches of mercury to pascals: <code>y = u*3386.389</code>. This is the conventional inch of mercury: mercury of 13595.1 kg/m3 (0 degC) at standard gravity.</p>
</html>"));
end from_inHg;
