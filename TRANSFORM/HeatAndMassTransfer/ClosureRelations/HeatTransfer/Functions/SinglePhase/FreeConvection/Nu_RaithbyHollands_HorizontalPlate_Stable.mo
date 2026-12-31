within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_RaithbyHollands_HorizontalPlate_Stable "Raithby and Hollands | Hot plate facing down or cold plate facing up"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on area over perimeter";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Average Nusselt number based on area over perimeter";
protected
  SI.NusseltNumber Nu_thin "For a thin boundary layer";
algorithm
  Nu_thin := 0.527*max(Ra, 1e-8)^(1/5)/(1 + (1.9/Pr)^(9/10))^(2/9);
  Nu := 2.5/log(1 + 2.5/Nu_thin);
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a horizontal plate with a stable layer of fluid at it: a hot plate that faces down, or a cold plate that faces up. From the correlation of Raithby and Hollands [Raithby1998].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Uniform surface temperature, <code>Ra</code> from 1e3 to 1e10. The fluid leaves over the edges of the plate: between walls the heat flow is smaller, down to conduction through the fluid.</li>
</ul>
<h4>References</h4>
<p>[Raithby1998] Raithby, G. D. and Hollands, K. G. T. <i>Natural Convection</i>. In: Rohsenow, W. M., Hartnett, J. P. and Cho, Y. I. (eds.), Handbook of Heat Transfer, 3rd ed., chapter 4. McGraw-Hill, 1998.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_RaithbyHollands_HorizontalPlate_Stable;
