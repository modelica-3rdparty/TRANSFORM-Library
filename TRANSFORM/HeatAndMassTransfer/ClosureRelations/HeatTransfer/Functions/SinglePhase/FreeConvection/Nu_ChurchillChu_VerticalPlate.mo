within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_ChurchillChu_VerticalPlate "Churchill and Chu | Vertical plate"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on the height";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Average Nusselt number based on the height";
algorithm
  Nu := (0.825 + 0.387*Ra^(1/6)/(1 + (0.492/Pr)^(9/16))^(8/27))^2;
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a vertical plate in a fluid at rest, laminar and turbulent, from the correlation of Churchill and Chu [Churchill1975a].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Uniform surface temperature, <code>Ra</code> up to 1e12.</li>
<li>Also for a vertical cylinder whose diameter is larger than <code>35*height/Gr^(1/4)</code>, with <code>Gr = Ra/Pr</code>. A thinner cylinder transfers more heat.</li>
</ul>
<h4>References</h4>
<p>[Churchill1975a] Churchill, S. W. and Chu, H. H. S. <i>Correlating Equations for Laminar and Turbulent Free Convection from a Vertical Plate</i>. International Journal of Heat and Mass Transfer 18 (11), 1323-1329, 1975.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_ChurchillChu_VerticalPlate;
