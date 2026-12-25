within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function from_mH2O_to_psi
  "Pressure: [m] -> [psi] | of water at 20 degC and 101325 Pa"
  extends SItf.Conversions.Functions.BaseClasses.PartialConversion;
  import Modelica.Constants.g_n;
algorithm
  y := to_psi(u)*(g_n*998.2071);
  annotation (Documentation(info="<html>
<p>Pressure in psi under a column of water at 20 degC and 101325 Pa (998.2071 kg/m3) at standard gravity that is <code>u</code> meters high: <code>y = u*998.2071*g_n/6894.75728</code>. Neither unit is the SI unit, so it does not suit the display of a pressure that is in pascals.</p>
</html>"));
end from_mH2O_to_psi;
