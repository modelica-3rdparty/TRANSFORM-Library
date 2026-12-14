within TRANSFORM.Utilities.CharacteristicNumbers;
function ReynoldsNumber_m_flow "Reynolds number from mass flow rate and viscosity"
  extends Modelica.Icons.Function;
  input SI.MassFlowRate m_flow "Mass flow rate";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.Length D
    "Characteristic dimension (e.g., hydraulic diameter)";
  input SI.Area A
    "Cross-sectional area of the flow";
  output SI.ReynoldsNumber Re "Reynolds number";
algorithm
  Re := abs(m_flow).*D./(A.*mu);
  annotation (Documentation(info="<html>
<p>Reynolds number from the mass flow rate: <code>Re = abs(m_flow)*D/(A*mu)</code>. Examples for <code>D</code> are on the page of <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.ReynoldsNumber\">ReynoldsNumber</a>.</p>
</html>"));
end ReynoldsNumber_m_flow;
