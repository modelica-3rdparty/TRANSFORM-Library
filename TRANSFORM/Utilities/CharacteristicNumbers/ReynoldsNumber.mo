within TRANSFORM.Utilities.CharacteristicNumbers;
function ReynoldsNumber "Reynolds number from velocity, density and viscosity"
  extends Modelica.Icons.Function;
  input SI.Velocity v "Mean flow velocity";
  input SI.Density rho "Fluid density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.Length D
    "Characteristic dimension (e.g., hydraulic diameter)";
  output SI.ReynoldsNumber Re "Reynolds number";
algorithm
  Re := abs(v).*rho.*D./mu;
  annotation (Documentation(info="<html>
<p>Ratio of inertial to viscous forces: <code>Re = abs(v)*rho*D/mu</code>, so it is positive for both flow directions. <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.ReynoldsNumber_m_flow\">ReynoldsNumber_m_flow</a> takes the mass flow rate instead of the velocity.</p>
<p>The following table gives examples for the characteristic dimension D and the velocity v for different fluid flow devices:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Device</th><th>Characteristic dimension D</th><th>Velocity v</th></tr>
<tr><td>Circular pipe</td><td>diameter</td><td>m_flow/rho/crossArea</td></tr>
<tr><td>Rectangular duct</td><td>4*crossArea/perimeter</td><td>m_flow/rho/crossArea</td></tr>
<tr><td>Wide duct</td><td>distance between narrow, parallel walls</td><td>m_flow/rho/crossArea</td></tr>
<tr><td>Packed bed</td><td>diameter of spherical particles/(1 - fluid fraction of total volume)</td><td>m_flow/rho/crossArea (without particles)</td></tr>
<tr><td>Device with rotating agitator</td><td>diameter of rotor</td><td>rotational speed*diameter of rotor</td></tr>
</table>
</html>"));
end ReynoldsNumber;
