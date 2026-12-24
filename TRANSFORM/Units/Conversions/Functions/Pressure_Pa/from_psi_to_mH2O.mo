within TRANSFORM.Units.Conversions.Functions.Pressure_Pa;
function from_psi_to_mH2O
  "Pressure: [psi] -> [m] | of water at 20 degC and 101325 Pa"
  extends SItf.Conversions.Functions.BaseClasses.PartialConversion;
  import Modelica.Constants.g_n;
algorithm
  y := from_psi(u)/(g_n*998.2071);
  annotation (Documentation(info="<html>
<p>Height in meters of a column of water at 20 degC and 101325 Pa (998.2071 kg/m3) at standard gravity whose weight gives the pressure <code>u</code> in psi: <code>y = u*6894.75728/(998.2071*g_n)</code>. Neither unit is the SI unit.</p>
</html>"));
end from_psi_to_mH2O;
