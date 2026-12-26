within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices;
function K_suddenContraction_Turbulent "Orifice | Sudden Contraction | Turbulent | Re > 1e4"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 4.9 - Sudden Contraction - Turbulent Region (Re > 1e4)
  extends TRANSFORM.Icons.Function;
  input SI.Area crossAreas[2] = {0.5,1.0} "Cross-sectional areas (order does not matter)";
  input SItf.NonDim CF = 1.0 "Correction factor";
  output SItf.NonDim K "Resistance coefficient";
protected
  SI.Area F0 = min(crossAreas) "Small cross-sectional area";
  SI.Area F1 = max(crossAreas) "Large cross-sectional area";
  SItf.NonDim R_F0F1 = F0/F1;
algorithm
  K := CF*0.5*(1.0 - R_F0F1)^(0.75);
  annotation (Documentation(info="<html>
<p>Loss coefficient of a sudden contraction for turbulent flow [Idelchik2007, Diagram 4.9]: <code>K = CF*0.5*(1 - A0/A1)^0.75</code> with the smaller area <code>A0</code> and the larger area <code>A1</code>. The loss of total pressure is <code>K*rho*v^2/2</code> with the velocity <code>v</code> in the smaller area.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers above about 10000, that of the smaller section with its hydraulic diameter.</li>
<li>The function does not know the direction of the flow. For flow from the smaller to the larger area, use <code>K_suddenExpansion_Turbulent</code>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik2007] Idelchik, I. E. and Ginevskiy, A. S. <i>Handbook of Hydraulic Resistance</i>. Begell House, 2007.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Functions/Orifices/K_suddenContraction_Turbulent.html\">Changes of flow area</a> (web page).</p>
</html>"));
end K_suddenContraction_Turbulent;
