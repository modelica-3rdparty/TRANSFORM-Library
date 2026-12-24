within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
function dp_of_m_flow "Pressure loss of the whole shell side from the mass flow rate"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate, positive from port a to port b";
  output SI.PressureDifference dp "Pressure loss, positive for flow from port a to port b";
algorithm
  dp := Internal.dp_ddp_of_m_flow(shell, rho, mu, mu_w, m_flow);
  annotation (smoothOrder=1, derivative(noDerivative=shell)=Internal.dp_of_m_flow_der, Documentation(info="<html>
<p>Friction loss of the shell side of a baffled heat exchanger from nozzle to nozzle, without static head, as the sum of the parts in this package. <code>m_flow_of_dp</code> is its inverse.</p>
<h4>Equations</h4>
<p><code>dp = (nBaffles - 1)*dp_CentralCross + dp_EndCross_a + dp_EndCross_b + nBaffles*dp_Window + dp_Nozzle_a + dp_Nozzle_b</code> [Gaddis2010, pp. 1092-1105]</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The loss rises steadily with the flow for a viscosity ratio <code>mu_w/mu</code> of up to about 50, if the tube pitches are at least 1.2 tube diameters. With a wall much more viscous than that it can fall between Reynolds numbers of 80 and 120.</li>
<li>It is odd in the flow, except that the nozzle the flow enters by has the larger coefficient.</li>
<li>Two factors of the method jump at a Reynolds number of 100. They are joined smoothly between 80 and 120.</li>
</ul>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
</html>"));
end dp_of_m_flow;
