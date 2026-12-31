within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_RaithbyHollands_HorizontalPlate_Unstable "Raithby and Hollands | Hot plate facing up or cold plate facing down"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on area over perimeter";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Average Nusselt number based on area over perimeter";
protected
  SI.NusseltNumber Nu_thin "Laminar, for a thin boundary layer";
  SI.NusseltNumber Nu_laminar "Laminar";
  SI.NusseltNumber Nu_turbulent "Turbulent";
algorithm
  // The logarithm is 1/Nu_thin without flow: with the limit both stay finite at Ra = 0
  Nu_thin := 0.560*max(Ra, 1e-8)^(1/4)/(1 + (0.492/Pr)^(9/16))^(4/9);
  Nu_laminar := 1.4/log(1 + 1.4/Nu_thin);
  Nu_turbulent := 0.14*Ra^(1/3)*(1 + 0.0107*Pr)/(1 + 0.01*Pr);
  Nu := (Nu_laminar^10 + Nu_turbulent^10)^(1/10);
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a horizontal plate that sets the fluid in motion: a hot plate that faces up, or a cold plate that faces down. From the correlation of Raithby and Hollands [Raithby1998], for laminar and turbulent flow.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Uniform surface temperature, <code>Ra</code> from 1 to 2e11 and <code>Pr</code> from 0.024 to 2000. The fluid can flow in from the edges.</li>
<li>For turbulent flow, <code>Ra</code> above about 1e7, the heat transfer coefficient does not depend on the size of the plate.</li>
</ul>
<h4>References</h4>
<p>[Raithby1998] Raithby, G. D. and Hollands, K. G. T. <i>Natural Convection</i>. In: Rohsenow, W. M., Hartnett, J. P. and Cho, Y. I. (eds.), Handbook of Heat Transfer, 3rd ed., chapter 4. McGraw-Hill, 1998.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_RaithbyHollands_HorizontalPlate_Unstable;
