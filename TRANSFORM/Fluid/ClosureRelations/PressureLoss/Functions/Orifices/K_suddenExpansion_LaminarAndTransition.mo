within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices;
function K_suddenExpansion_LaminarAndTransition
  "Orifice | Sudden Expansion | Laminar and Transition | Re < 3.3e3 | Uniform Velocity Distribution"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 4.1 - Sudden Expansion - Transition and laminar regions (Re < 3.3e3)
  extends TRANSFORM.Icons.Function;
  input SI.Area crossAreas[2] = {0.5,1.0} "Cross-sectional areas (order does not matter)";
  input SI.ReynoldsNumber Re "Reynolds number";
  input SItf.NonDim CF=1.0 "Correction factor (e.g., 0.6 with baffles)";
  output SItf.NonDim K "Resistance coefficient";
protected
  SI.Area F0 = min(crossAreas) "Small cross-sectional area";
  SI.Area F1 = max(crossAreas) "Large cross-sectional area";
  SItf.NonDim R_F0F1 = F0/F1;
  Real dataR_F0F1[6]={0.1,0.2,0.3,0.4,0.5,0.6};
  Real dataRe[13]={10,15,20,30,40,50,1e2,2e2,5e2,1e3,2e3,3e3,4e3};
  Real data[size(dataR_F0F1, 1),size(dataRe, 1)]=[3.1,3.2,3,2.4,2.15,1.95,1.7,1.65,
      1.7,2,1.6,1,0.81; 3.1,3.2,2.8,2.2,1.85,1.65,1.4,1.3,1.3,1.6,1.25,0.7,0.64;
      3.1,3.1,2.6,2,1.6,1.4,1.2,1.1,1.1,1.3,0.95,0.6,0.5; 3.1,3,2.4,1.8,1.5,1.3,
      1.1,1,0.85,1.05,0.8,0.4,0.36; 3.1,2.8,2.3,1.65,1.35,1.15,0.9,0.75,0.65,0.9,
      0.65,0.3,0.25;3.1,2.7,2.15,1.55,1.25,1.05,0.8,0.6,0.4,0.6,0.5,0.2,0.16];
algorithm
  // Outside the table: below Re = 10 the laminar loss 30/Re [Idelchik], joined to the
  // table from Re = 5 to 10; above an area ratio of 0.6 the loss falls to zero at
  // equal areas as the turbulent one does
  K := CF*TRANSFORM.Math.spliceTanh(
    TRANSFORM.Math.interpolate2D(
      x=dataR_F0F1,
      y=dataRe,
      data=data,
      xi=R_F0F1,
      yi=Re,
      useBound=true),
    30/max(Re, 1e-3),
    Re - 7.5,
    2.5)*(if R_F0F1 > 0.6 then ((1 - R_F0F1)/(1 - 0.6))^2 else 1);
  annotation (Documentation(info="<html>
<p>Loss coefficient of a sudden expansion for laminar and transitional flow [Idelchik2007, Diagram 4.1]: a table over the area ratio and the Reynolds number. The loss of total pressure is <code>K*rho*v^2/2</code> with the velocity <code>v</code> in the smaller area.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The Reynolds number is that of the smaller section, with its hydraulic diameter.</li>
<li>For Reynolds numbers up to about 3300. Above the table the last column is held: use <code>K_suddenExpansion</code> if the flow can become turbulent.</li>
<li>Below a Reynolds number of 10 the coefficient goes over to <code>30/Re</code>.</li>
<li>The table covers area ratios from 0.1 to 0.6. Below 0.1 the value at 0.1 is used. Above 0.6 the value falls to zero at equal areas, an assumption without data.</li>
<li>For a uniform velocity in the smaller section. A developed profile there, laminar above all, gives a larger loss.</li>
<li>The function does not know the direction of the flow. For flow from the larger to the smaller area, use <code>K_suddenContraction_LaminarAndTransition</code>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik2007] Idelchik, I. E. and Ginevskiy, A. S. <i>Handbook of Hydraulic Resistance</i>. Begell House, 2007.</p>
</html>"));
end K_suddenExpansion_LaminarAndTransition;
