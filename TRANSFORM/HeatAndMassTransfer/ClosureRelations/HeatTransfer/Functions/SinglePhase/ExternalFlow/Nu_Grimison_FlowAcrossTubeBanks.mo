within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow;
function Nu_Grimison_FlowAcrossTubeBanks "Grimison | Flow across tube bundles | 1.13*C_1*C_2*Re_Dmax^m*Pr^(1/3)"
  input SI.ReynoldsNumber Re "Reynolds number of the velocity in front of the bank, based on D";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.Length D "Tube diameter";
  input SI.Length S_T "Transverse (within same row) tube pitch";
  input SI.Length S_L "Longitudinal (between rows) tube pitch";
  input Real nRows=10 "# of tube rows in flow direction, no effect above 10";
  input Boolean tubesAligned=false "= true for aligned tube rows, false for staggered";
  output SI.NusseltNumber Nu "Nusselt number - Eq. 7.60 and 7.61";
protected
  SItf.NonDim A "Maximum velocity correction factor - S1:Eq. 7.62 or 7.63";
  SI.Length S_D=(S_L^2 + 0.25*S_T^2)^(0.5)
    "Shortest distance between tube centers of neighboring tube rows - S1:No Eq. number but between Eq. 7.62 and 7.63";
  SItf.NonDim C_1 "Interpolated constant - S1:Table 7.5";
  SItf.NonDim m "Interpolated constant - S1:Table 7.5";
  SItf.NonDim C_2 "Tube rows correction coefficient - S1:Table 7.6";
  SI.ReynoldsNumber Re_Dmax "Corrected reynolds number based on tube diameter - S1:Eq. 7.59";
  // S1:Table 7.5
  Real[4] ST_D={1.25,1.50,2.00,3.00};
  Real[4] SL_Da={1.25,1.50,2.00,3.00};
  Real[8] SL_Ds={0.60,0.90,1.00,1.125,1.25,1.50,2.00,3.00};
  Real[size(SL_Da, 1),size(ST_D, 1)] C_1a=[0.348,0.275,0.1,0.0633; 0.367,0.25,0.101,
      0.0678; 0.418,0.299,0.229,0.198; 0.29,0.357,0.374,0.286];
  Real[size(SL_Da, 1),size(ST_D, 1)] m_a=[0.592,0.608,0.704,0.752; 0.586,0.62,0.702,
      0.744; 0.57,0.602,0.632,0.648; 0.601,0.584,0.581,0.608];
  Real[size(SL_Ds, 1),size(ST_D, 1)] C_1s=[0.518,0.497,0.446,0.213; 0.518,0.497,
      0.446,0.401; 0.518,0.497,0.462,0.46; 0.518,0.501,0.478,0.518; 0.518,0.505,
      0.519,0.522; 0.451,0.46,0.452,0.488; 0.404,0.416,0.482,0.449; 0.31,0.356,0.44,
      0.428];
  Real[size(SL_Ds, 1),size(ST_D, 1)] m_s=[0.556,0.558,0.571,0.636; 0.556,0.558,0.571,
      0.581; 0.556,0.558,0.568,0.571; 0.556,0.556,0.565,0.56; 0.556,0.554,0.556,
      0.562; 0.568,0.562,0.568,0.568; 0.572,0.568,0.556,0.57; 0.592,0.58,0.562,0.574];
  // S1:Table 7.6
  Real[10] N_L={1,2,3,4,5,6,7,8,9,10};
  Real[size(N_L, 1)] C_2a={0.64,0.80,0.87,0.90,0.92,0.94,0.96,0.98,0.99,1.0};
  Real[size(N_L, 1)] C_2s={0.68,0.75,0.83,0.89,0.92,0.95,0.97,0.98,0.99,1.0};
algorithm
  assert(S_T > D and (tubesAligned or S_D > D and (nRows < 3 or 2*S_L > D)), "The tubes of the bank touch or overlap: S_T must be larger than the tube diameter D. In a staggered bank the diagonal distance sqrt(S_L^2 + (S_T/2)^2) must be larger than D too and, with three rows or more, also 2*S_L, because tubes two rows apart stand behind each other.");
  assert(not tubesAligned or S_L > D, "The aligned tubes of the bank touch in the direction of flow: the correlation is used at the edge of its table, S_L = 1.25*D. Set S_L.",
    level=AssertionLevel.warning);
  if tubesAligned then
    C_1 := TRANSFORM.Math.interpolate2D(
      SL_Da,
      ST_D,
      C_1a,
      S_L/D,
      S_T/D,
      true);
    m := TRANSFORM.Math.interpolate2D(
      SL_Da,
      ST_D,
      m_a,
      S_L/D,
      S_T/D,
      true);
    C_2 := Math.interpolate_wLimit(
      N_L,
      C_2a,
      nRows,
      useBound=true);
  else
    C_1 := TRANSFORM.Math.interpolate2D(
      SL_Ds,
      ST_D,
      C_1s,
      S_L/D,
      S_T/D,
      true);
    m := TRANSFORM.Math.interpolate2D(
      SL_Ds,
      ST_D,
      m_s,
      S_L/D,
      S_T/D,
      true);
    C_2 := Math.interpolate_wLimit(
      N_L,
      C_2s,
      nRows,
      useBound=true);
  end if;
  if tubesAligned or S_D >= 0.5*(S_T + D) then
    A := S_T/(S_T - D);
  else
    A := 0.5*S_T/(S_D - D);
  end if;
  // Level below 100, far outside the range: a power law has an infinite slope at zero, and a fluid at rest that expands would drive its own heat transfer
  Re_Dmax := TRANSFORM.Math.smoothMax_quadratic(A*abs(Re), 50, 50);
  Nu := 1.13*C_1*C_2*Re_Dmax^m*Pr^(1/3);
  annotation (Documentation(info="<html>
<p>Nusselt number of round tubes in cross flow, as the average over the whole bank, from the correlation of Grimison [Grimison1937] with the constants tabulated in [Incropera2007].</p>
<h4>Equations</h4>
<p><code>C_1</code> and <code>m</code> depend on the two pitches, <code>C_2</code> on the number of tube rows:</p>
<pre>
Nu = 1.13*C_1*C_2*Re_Dmax^m*Pr^(1/3)
Re_Dmax = Re*S_T/(S_T - D)                 narrowest gap in the row
Re_Dmax = Re*S_T/(2*(S_D - D))             narrowest gap on the diagonal, staggered only
S_D = sqrt(S_L^2 + (S_T/2)^2)
</pre>
<p>The narrowest gap is on the diagonal if <code>2*(S_D - D)</code> is smaller than <code>S_T - D</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Prandtl numbers above 0.7 and 2000 &lt; <code>Re_Dmax</code> &lt; 40000. <code>Re_Dmax</code> belongs to the velocity in the narrowest gap. The function computes it from <code>Re</code>, which belongs to the velocity in front of the bank. Below 100 it levels out to 50 for a fluid at rest, so that the slope stays finite.</li>
<li>The constants are tabulated for <code>S_T/D</code> from 1.25 to 3 and for <code>S_L/D</code> from 1.25 to 3 (aligned) or 0.6 to 3 (staggered). Outside, the value at the edge of the table is used. Tubes that touch or overlap stop the run, or give a warning if they are aligned and touch in the direction of flow.</li>
<li>For some staggered pitches the source has no constants: <code>S_L/D</code> of 0.6 with <code>S_T/D</code> of 1.25, 1.5 and 2; 0.9 with 1.25 and 1.5; 1 with 1.25, 2 and 3; 1.125 with 1.25 and 1.5. The function fills these from the neighboring <code>S_L/D</code> at the same <code>S_T/D</code>, so there and between them its values do not rest on measurements.</li>
</ul>
<p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Grimison_tubeArrangement.jpg\" alt=\"Aligned and staggered tube arrangements with pitches S_L, S_T, S_D and diameter D\"/></p>
<h4>References</h4>
<p>[Grimison1937] Grimison, E. D. <i>Correlation and Utilization of New Data on Flow Resistance and Heat Transfer for Cross Flow of Gases over Tube Banks</i>. Transactions of the ASME 59, 583-594, 1937. https://doi.org/10.1115/1.4020557</p>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_Grimison_FlowAcrossTubeBanks.html\">Heat transfer across a tube bank (Grimison)</a> (web page).</p>
</html>"));
end Nu_Grimison_FlowAcrossTubeBanks;
