within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_Hollands_HorizontalLayer "Hollands et al. | Horizontal layer heated from below"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra "Rayleigh number based on the thickness, negative if the upper surface is the warmer one";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Nusselt number based on the thickness, 1 for conduction alone";
protected
  SI.RayleighNumber Ra_flow "Rayleigh number, at least the value at which the flow begins";
  Real k_1 "Coefficient of the layers at the surfaces";
  Real r "Rayleigh number over a limit that depends on the Prandtl number, to the power 1/3";
algorithm
  Ra_flow := max(Ra, 1708);
  k_1 := 1.44/(1 + 0.018/Pr + 0.00136/Pr^2);
  r := Ra_flow^(1/3)/(75*exp(1.5/sqrt(Pr)));
  Nu := 1 + (1 - 1708/Ra_flow)*(k_1 + 2*r^(1 - log(r))) + max(0, (Ra_flow/5830)^(1/3) - 1);
  annotation (Documentation(info="<html>
<p>Nusselt number of a horizontal layer of fluid between two surfaces, from the correlation of Hollands, Raithby and Konicek [Hollands1975]. Below <code>Ra = 1708</code>, and with the warmer surface above, the fluid is at rest and <code>Nu = 1</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The layer is much wider than it is thick. Made for air and water.</li>
</ul>
<h4>References</h4>
<p>[Hollands1975] Hollands, K. G. T., Raithby, G. D. and Konicek, L. <i>Correlation Equations for Free Convection Heat Transfer in Horizontal Layers of Air and Water</i>. International Journal of Heat and Mass Transfer 18 (7-8), 879-884, 1975.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_Hollands_HorizontalLayer;
