within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_ChurchillChu_HorizontalCylinder "Churchill and Chu | Horizontal cylinder"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on the diameter";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Average Nusselt number based on the diameter";
algorithm
  Nu := (0.60 + 0.387*Ra^(1/6)/(1 + (0.559/Pr)^(9/16))^(8/27))^2;
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a long horizontal cylinder in a fluid at rest, from the correlation of Churchill and Chu [Churchill1975b].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Uniform surface temperature, <code>Ra</code> up to 1e12. The ends are not in it.</li>
</ul>
<h4>References</h4>
<p>[Churchill1975b] Churchill, S. W. and Chu, H. H. S. <i>Correlating Equations for Laminar and Turbulent Free Convection from a Horizontal Cylinder</i>. International Journal of Heat and Mass Transfer 18 (9), 1049-1053, 1975.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_ChurchillChu_HorizontalCylinder;
