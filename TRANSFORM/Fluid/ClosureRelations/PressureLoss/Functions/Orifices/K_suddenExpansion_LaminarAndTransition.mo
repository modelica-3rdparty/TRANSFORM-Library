within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices;
function K_suddenExpansion_LaminarAndTransition
  "Orifice | Sudden Expansion | Laminar and Transition | Re < 3.5e3 | Uniform Velocity Distribution"
  // Source: Idelčik, I. E. & Ginevskiĭ, A. S. Handbook of hydraulic resistance. (Begell House, 2007).
  // Diagram 4.1 - Sudden Expansion - Transition and laminar regions (Re < 3.5e3)
  // The table and its last column at 3.5e3 are those of the translation of 1966 (AEC-tr-6630, diagram 4-1)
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
  Real dataRe[13]={10,15,20,30,40,50,1e2,2e2,5e2,1e3,2e3,3e3,3.5e3};
  Real data[size(dataR_F0F1, 1),size(dataRe, 1)]=[3.1,3.2,3,2.4,2.15,1.95,1.7,1.65,
      1.7,2,1.6,1,0.81; 3.1,3.2,2.8,2.2,1.85,1.65,1.4,1.3,1.3,1.6,1.25,0.7,0.64;
      3.1,3.1,2.6,2,1.6,1.4,1.2,1.1,1.1,1.3,0.95,0.6,0.5; 3.1,3,2.4,1.8,1.5,1.3,
      1.1,1,0.85,1.05,0.8,0.4,0.36; 3.1,2.8,2.3,1.65,1.35,1.15,0.9,0.75,0.65,0.9,
      0.65,0.3,0.25;3.1,2.7,2.15,1.55,1.25,1.05,0.8,0.6,0.4,0.6,0.5,0.2,0.16];
  // From Re = 2000 to 3000 a straight line between the points of the table can fall faster than Re^-2, so
  // that the loss, K*Re^2, falls while the flow rises. There K follows Re^-1.9 through the point at 3000
  constant SI.ReynoldsNumber Re_A=2000 "Start of the interval of the table";
  constant SI.ReynoldsNumber Re_B=3000 "End of the interval of the table";
  constant Real n=1.9 "Exponent of the steepest fall allowed";
  Real k "Value of the table";
  Real k_A "Value of the table at Re_A";
  Real k_B "Value at Re_B; above the table where the table itself falls faster, at area ratios above 0.5";
algorithm
  k := TRANSFORM.Math.interpolate2D(
    x=dataR_F0F1,
    y=dataRe,
    data=data,
    xi=R_F0F1,
    yi=Re,
    useBound=true);
  // The loss always rises, at least with Re^0.1, so that every pressure difference has one flow
  if Re > Re_A then
    k_A := TRANSFORM.Math.interpolate2D(
      x=dataR_F0F1,
      y=dataRe,
      data=data,
      xi=R_F0F1,
      yi=Re_A,
      useBound=true);
    k_B := max(TRANSFORM.Math.interpolate2D(
      x=dataR_F0F1,
      y=dataRe,
      data=data,
      xi=R_F0F1,
      yi=Re_B,
      useBound=true), k_A*(Re_A/Re_B)^n);
    if Re < Re_B then
      k := min(k_A + (k_B - k_A)*(Re - Re_A)/(Re_B - Re_A), k_B*(Re_B/Re)^n);
    else
      k := max(k, k_B*(Re_B/Re)^n);
    end if;
  end if;
  // Outside the table: below Re = 10 the laminar loss 30/Re [Idelchik], joined to the
  // table from Re = 5 to 10; above an area ratio of 0.6 the loss falls to zero at
  // equal areas as the turbulent one does
  K := CF*TRANSFORM.Math.spliceTanh(
    k,
    30/max(Re, 1e-3),
    Re - 7.5,
    2.5)*(if R_F0F1 > 0.6 then ((1 - R_F0F1)/(1 - 0.6))^2 else 1);
  annotation (Documentation(info="<html>
<p>Loss coefficient of a sudden expansion for laminar and transitional flow [Idelchik2007, Diagram 4.1]: a table, that of the edition of 1966 [Idelchik1966, Diagram 4-1], over the area ratio and the Reynolds number. The loss of total pressure is <code>K*rho*v^2/2</code> with the velocity <code>v</code> in the smaller area.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The Reynolds number is that of the smaller section, with its hydraulic diameter.</li>
<li>For Reynolds numbers up to about 3500. Above the table the last column is held: use <code>K_suddenExpansion</code> if the flow can become turbulent.</li>
<li>Between Reynolds numbers of 2000 and 3000 the value is not always read in a straight line: where the pressure loss would then fall while the flow rises, a curve through the same two points is used, so that one pressure drop gives one flow. It lies up to 11 % below the line, for area ratios from about 0.13 to 0.27 and above 0.33.</li>
<li>For area ratios above 0.5 the table itself falls too fast. There the value is held above the table for the same reason, by up to 16 % at a Reynolds number of 3000 and a ratio of 0.6, and less up to about 3400.</li>
<li>Below a Reynolds number of 10 the coefficient goes over to <code>30/Re</code>.</li>
<li>The table covers area ratios from 0.1 to 0.6. Below 0.1 the value at 0.1 is used. Above 0.6 the value falls to zero at equal areas, an assumption without data.</li>
<li>For a uniform velocity in the smaller section. A developed profile there, laminar above all, gives a larger loss.</li>
<li>The function does not know the direction of the flow. For flow from the larger to the smaller area, use <code>K_suddenContraction_LaminarAndTransition</code>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik1966] Idelchik, I. E. <i>Handbook of Hydraulic Resistance: Coefficients of Local Resistance and of Friction</i>. AEC-tr-6630, U.S. Atomic Energy Commission, 1966.</p>
<p>[Idelchik2007] Idelchik, I. E. and Ginevskiy, A. S. <i>Handbook of Hydraulic Resistance</i>. Begell House, 2007.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Functions/Orifices/K_suddenExpansion_LaminarAndTransition.html\">Changes of flow area</a> (web page).</p>
</html>"));
end K_suddenExpansion_LaminarAndTransition;
