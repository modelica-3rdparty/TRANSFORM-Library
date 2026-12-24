within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices;
function K_suddenExpansion
  "Orifice | Sudden Expansion | Laminar, Transition, and Turbulent | Uniform Velocity Distribution"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 4.1 - Sudden Expansion - Laminar, Transition, and Turbulent Region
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
  SI.ReynoldsNumber Re_center=3.3e3 "Re smoothing transition center";
  SI.ReynoldsNumber Re_width=200 "Re smoothing transition width";
algorithm
  K_lam := K_suddenExpansion_LaminarAndTransition(
    crossAreas,
    Re,
    CFs[1]);
  K_turb := K_suddenExpansion_Turbulent(crossAreas, CFs[2]);
  K := TRANSFORM.Math.spliceTanh(
    K_turb,
    K_lam,
    Re - Re_center,
    Re_width);
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Loss coefficient of a sudden expansion for laminar to turbulent flow [Idelchik2007, Diagram 4.1]: <code>K = (1 - A0/A1)^2</code> in turbulent flow, with the smaller area <code>A0</code> and the larger area <code>A1</code>; a table over the area ratio and the Reynolds number below. The loss of total pressure is <code>K*rho*v^2/2</code> with the velocity <code>v</code> in the smaller area.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The Reynolds number is that of the smaller section, with its hydraulic diameter.</li>
<li>The turbulent equation takes over from the table at a Reynolds number of 3300. The two do not meet there: the coefficient changes within a few hundred in the Reynolds number.</li>
<li>Below a Reynolds number of 10 the coefficient goes over to <code>30/Re</code>.</li>
<li>The table covers area ratios from 0.1 to 0.6. Below 0.1 the value at 0.1 is used. Above 0.6 the value falls to zero at equal areas, an assumption without data.</li>
<li>For a uniform velocity in the smaller section. A developed profile there, laminar above all, gives a larger loss.</li>
<li>The function does not know the direction of the flow. For flow from the larger to the smaller area, use <code>K_suddenContraction</code>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik2007] Idelchik, I. E. and Ginevskiy, A. S. <i>Handbook of Hydraulic Resistance</i>. Begell House, 2007.</p>
</html>"));
end K_suddenExpansion;
