within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function to_Torr "Pressure: [Pa] -> [Torr]"
  extends BaseClasses.to;
algorithm
  y := u / 133.322368;
  annotation (Documentation(info="<html>
<p>Converts a pressure from pascals to torr: <code>y = u/133.322368</code>. A torr is 1/760 of a standard atmosphere, for practical use the same as a millimeter of mercury.</p>
</html>"));
end to_Torr;
