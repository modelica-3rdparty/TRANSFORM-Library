within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function to_atm "Pressure: [Pa] -> [atm]"
  extends BaseClasses.to;
algorithm
  y := u/101325;
  annotation (Documentation(info="<html>
<p>Converts a pressure from pascals to standard atmospheres: <code>y = u/101325</code>. The technical atmosphere (98066.5 Pa) is another unit.</p>
</html>"));
end to_atm;
