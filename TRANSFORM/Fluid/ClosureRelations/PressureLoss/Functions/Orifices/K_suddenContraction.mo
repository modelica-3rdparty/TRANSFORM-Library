within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices;
function K_suddenContraction
  "Orifice | Sudden Contraction | Laminar, Transition, and Turbulent | Uniform Velocity Distribution"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 4.9 and 4.10 - Sudden Contraction - Laminar, Transition, and Turbulent Region
  extends TRANSFORM.Icons.Function;
  input SI.Area crossAreas[2]={0.5,1.0}
    "Cross-sectional areas (order does not matter)";
  input SI.ReynoldsNumber Re "Reynolds number";
  input SItf.NonDim CFs[2]={1.0,1.0}
    "Correction factor {laminar/transition,turbulent}";
  output SItf.NonDim K "Resistance coefficient";
protected
  SItf.NonDim K_lam;
  SItf.NonDim K_turb;
  SI.ReynoldsNumber Re_center=1e4 "Re smoothing transition center";
  SI.ReynoldsNumber Re_width=1000 "Re smoothing transition width";
algorithm
  K_lam := K_suddenContraction_LaminarAndTransition(
    crossAreas,
    Re,
    CFs[1]);
  K_turb := K_suddenContraction_Turbulent(crossAreas, max(CFs));
  K := TRANSFORM.Math.spliceTanh(
    K_turb,
    K_lam,
    Re - Re_center,
    Re_width);
  // A lower turbulent factor comes in as fast as the loss of equal factors allows, so that the loss still rises
  if CFs[2] < CFs[1] and Re > Re_center - Re_width and K > 0 then
    K := K*max(CFs[2]/CFs[1], (K_suddenContraction_LaminarAndTransition(
      crossAreas,
      Re_center - Re_width,
      CFs[1])*(Re_center - Re_width)^2/(K*Re^2))^0.95);
  end if;
  annotation (smoothOrder=0, Documentation(info="<html>
<p>Loss coefficient of a sudden contraction for laminar to turbulent flow [Idelchik2007, Diagrams 4.9 and 4.10]: <code>K = 0.5*(1 - A0/A1)^0.75</code> in turbulent flow, with the smaller area <code>A0</code> and the larger area <code>A1</code>; a table over the area ratio and the Reynolds number below. The loss of total pressure is <code>K*rho*v^2/2</code> with the velocity <code>v</code> in the smaller area.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The Reynolds number is that of the smaller section, with its hydraulic diameter.</li>
<li>The turbulent equation takes over from the table at a Reynolds number of 10000. The two do not meet there: the coefficient changes between 9000 and 11000.</li>
<li>With a turbulent correction factor below the laminar one the loss does not fall at once: from a Reynolds number of 9000 it rises only slowly with the flow, until it meets the turbulent equation, so that one pressure drop gives one flow. With <code>CFs = {1, 0.5}</code> this is at a Reynolds number between 12400 and 14000, depending on the area ratio.</li>
<li>Below a Reynolds number of 10 the coefficient goes over to <code>30/Re</code>.</li>
<li>The table covers area ratios from 0.1 to 0.6. Below 0.1 the value at 0.1 is used. Above 0.6 the value falls to zero at equal areas, an assumption without data.</li>
<li>The function does not know the direction of the flow. For flow from the smaller to the larger area, use <code>K_suddenExpansion</code>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik2007] Idelchik, I. E. and Ginevskiy, A. S. <i>Handbook of Hydraulic Resistance</i>. Begell House, 2007.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Functions/Orifices/K_suddenContraction.html\">Changes of flow area</a> (web page).</p>
</html>"));
end K_suddenContraction;
