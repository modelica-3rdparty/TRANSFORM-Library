within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_Churchill_Sphere "Churchill | Sphere"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on the diameter";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SI.NusseltNumber Nu "Average Nusselt number based on the diameter";
algorithm
  Nu := 2 + 0.589*Ra^(1/4)/(1 + (0.469/Pr)^(9/16))^(4/9);
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a sphere in a fluid at rest, from the correlation of Churchill [Churchill1983]. Without flow it is 2, the value for conduction into still fluid.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Uniform surface temperature, <code>Ra</code> up to 1e11 and <code>Pr</code> above 0.7.</li>
</ul>
<h4>References</h4>
<p>[Churchill1983] Churchill, S. W. <i>Free Convection around Immersed Bodies</i>. In: Schl&uuml;nder, E. U. (ed.), Heat Exchanger Design Handbook, section 2.5.7. Hemisphere, 1983.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_Churchill_Sphere;
