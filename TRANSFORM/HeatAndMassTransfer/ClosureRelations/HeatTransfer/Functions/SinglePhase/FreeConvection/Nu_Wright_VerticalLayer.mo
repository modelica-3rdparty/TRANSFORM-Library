within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
function Nu_Wright_VerticalLayer "Wright | Vertical layer of gas between two surfaces"
  extends TRANSFORM.Icons.Function;
  input SI.RayleighNumber Ra(min=0) "Rayleigh number based on the thickness";
  input Real aspectRatio "Height over thickness";
  output SI.NusseltNumber Nu "Average Nusselt number based on the thickness, 1 for conduction alone";
algorithm
  // The published factors 0.028154 and 0.0673838 leave steps of 0.6 % at 1e4 and 5e4, at which a given heat flow has no solution. With these two the laws meet.
  Nu := max(if Ra <= 1e4 then 1 + 1.7596678e-10*Ra^2.2984755 elseif Ra <= 5e4 then 0.02830806*Ra^0.4134 else 0.06731953*Ra^(1/3),
    0.242*(Ra/aspectRatio)^0.272);
  annotation (Documentation(info="<html>
<p>Average Nusselt number of a vertical layer of gas between two surfaces, from the correlation of Wright [Wright1996]. The standard ISO 15099 uses it for windows [ISO15099].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For gases. Measured with layers whose height is 5 to 110 times the thickness and <code>Ra</code> up to 1e7. A liquid has another Nusselt number at the same <code>Ra</code>.</li>
<li>Top and bottom of the layer are closed.</li>
</ul>
<h4>References</h4>
<p>[Wright1996] Wright, J. L. <i>A Correlation to Quantify Convective Heat Transfer Between Vertical Window Glazings</i>. ASHRAE Transactions 102 (1), 940-946, 1996.</p>
<p>[ISO15099] ISO 15099:2003 <i>Thermal Performance of Windows, Doors and Shading Devices - Detailed Calculations</i>, section 5.3.3.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end Nu_Wright_VerticalLayer;
