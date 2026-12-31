within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model FlowAcrossTubeBundles_Grimison "Grimison | Flow across tube bundles | 1.13*C_1*C_2*Re_Dmax^m*Pr^(1/3)"
  extends PartialSinglePhase;
  parameter Boolean tubesAligned=false "= true for aligned tube rows, false for staggered";
  parameter Real nRows=10 "# of tube rows in flow direction, no effect above 10";
  input SI.Length D "Outer diameter of the tubes in the bank" annotation(Dialog(group="Inputs"));
  input SI.Length S_T = 1.0*D "Transverse (within same row) tube pitch" annotation(Dialog(group="Inputs"));
  input SI.Length S_L = 1.0*D "Longitudinal (between rows) tube pitch" annotation(Dialog(group="Inputs"));
protected
  Modelica.Blocks.Sources.RealExpression R_T(y=S_T/D) "Ratio of S_T/D"
    annotation (Placement(transformation(extent={{-90,-54},{-70,-34}})));
  Modelica.Blocks.Sources.RealExpression R_L(y=S_L/D) "Ratio of S_L/D"
    annotation (Placement(transformation(extent={{-90,-26},{-70,-6}})));
  Modelica.Blocks.Tables.CombiTable2Ds C_1a(table=[0.0,1.25,1.50,2.00,
        3.00; 1.25,0.348,0.275,0.100,0.0633; 1.50,0.367,0.250,0.101,
        0.0678; 2.00,0.418,0.299,0.229,0.198; 3.00,0.290,0.357,0.374,
        0.286],
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "Constant C_1 of aligned tubes" annotation (Placement(
        transformation(extent={{-40,0},{-20,20}})));
  Modelica.Blocks.Tables.CombiTable2Ds m_a(table=[0.0,1.25,1.50,2.00,
        3.00; 1.25,0.592,0.608,0.704,0.752; 1.50,0.586,0.620,0.702,0.744;
        2.00,0.570,0.602,0.632,0.648; 3.00,0.601,0.584,0.581,0.608],
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint)
    "Exponent m of aligned tubes" annotation (Placement(transformation(extent={
            {-40,-26},{-20,-6}})));
  Modelica.Blocks.Tables.CombiTable2Ds m_s(table=[0.0,1.25,1.50,2.00,
        3.00; 0.600,0.556,0.558,0.571,0.636; 0.900,0.556,0.558,0.571,
        0.581; 1.000,0.556,0.558,0.568,0.571; 1.125,0.556,0.556,0.565,
        0.560; 1.250,0.556,0.554,0.556,0.562; 1.500,0.568,0.562,0.568,
        0.568; 2.000,0.572,0.568,0.556,0.570; 3.000,0.592,0.580,0.562,
        0.574],
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "Exponent m of staggered tubes" annotation (Placement(
        transformation(extent={{-40,-80},{-20,-60}})));
  Modelica.Blocks.Tables.CombiTable2Ds C_1s(table=[0.0,1.25,1.50,2.00,
        3.00; 0.600,0.518,0.497,0.446,0.213; 0.900,0.518,0.497,0.446,
        0.401; 1.000,0.518,0.497,0.462,0.460; 1.125,0.518,0.501,0.478,
        0.518; 1.250,0.518,0.505,0.519,0.522; 1.500,0.451,0.460,0.452,
        0.488; 2.000,0.404,0.416,0.482,0.449; 3.000,0.310,0.356,0.440,
        0.428],
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "Constant C_1 of staggered tubes" annotation (Placement(
        transformation(extent={{-40,-54},{-20,-34}})));
  // S1:Table 7.6
  Real[10] N_L={1,2,3,4,5,6,7,8,9,10};
  Real[size(N_L, 1)] C_2a={0.64,0.80,0.87,0.90,0.92,0.94,0.96,0.98,0.99,1.0};
  Real[size(N_L, 1)] C_2s={0.68,0.75,0.83,0.89,0.92,0.95,0.97,0.98,0.99,1.0};
  SItf.NonDim A "Maximum velocity correction factor";
  SI.Length S_D = (S_L^2+0.25*S_T^2)^(0.5) "Shortest distance between tube centers of neighboring tube rows";
  SItf.NonDim C_1 "Interpolated constant of the correlation";
  SItf.NonDim m "Interpolated exponent to Reynolds number";
  SItf.NonDim C_2 "Correction for the number of tube rows";
  SI.ReynoldsNumber[nHT] Res_Dmax "Reynolds number at the maximum velocity, based on tube diameter";
equation
  // Where the pitches are wrong, A is 1 so that the run reaches this message
  assert(S_T > D and (tubesAligned or S_D > D and (nRows < 3 or 2*S_L > D)), "The tubes of the bank touch or overlap: S_T must be larger than the tube diameter D. In a staggered bank the diagonal distance sqrt(S_L^2 + (S_T/2)^2) must be larger than D too and, with three rows or more, also 2*S_L, because tubes two rows apart stand behind each other.");
  assert(not tubesAligned or S_L > D, "The aligned tubes of the bank touch in the direction of flow: the correlation is used at the edge of its table, S_L = 1.25*D. Set S_L.",
    level=AssertionLevel.warning);
  assert(tubesAligned or abs(S_L - D) > 1e-6*D, "The longitudinal pitch S_L of the staggered bank is the tube diameter D, its default. Set S_L if the rows of the bank stand at another distance.",
    level=AssertionLevel.warning);
  if tubesAligned or S_D >= 0.5*(S_T+D) then
    A = noEvent(if S_T > D then S_T/(S_T - D) else 1);
  else
    A = noEvent(if S_D > D then 0.5*S_T/(S_D - D) else 1);
  end if;
  if tubesAligned then
    C_1 = C_1a.y;
    m = m_a.y;
    C_2 = Math.interpolate_wLimit(
      N_L,
      C_2a,
      nRows,
      useBound=true);
  else
    C_1 = C_1s.y;
    m = m_s.y;
    C_2 =  Math.interpolate_wLimit(
      N_L,
      C_2s,
      nRows,
      useBound=true);
  end if;
  for i in 1:nHT loop
    // Level below 100, far outside the range: a power law has an infinite slope at zero, and a fluid at rest that expands would drive its own heat transfer
    Res_Dmax[i] = TRANSFORM.Math.smoothMax_quadratic(A*Res[i]*D/dimensions[i], 50, 50);
    for j in 1:nSurfaces loop
      Nus[i,j] = 1.13*C_1*C_2*Res_Dmax[i]^m*Prs[i]^(1/3);
      alphas[i,j] =Nus[i, j]*mediaProps[i].lambda/D;
    end for;
  end for;
  connect(R_L.y, C_1a.u1) annotation (Line(points={{-69,-16},{-60,-16},{-60,16},
          {-42,16}}, color={0,0,127}));
  connect(m_a.u1, C_1a.u1) annotation (Line(points={{-42,-10},{-60,-10},{-60,16},
          {-42,16}}, color={0,0,127}));
  connect(m_s.u1, C_1a.u1) annotation (Line(points={{-42,-64},{-60,-64},{-60,16},
          {-42,16}}, color={0,0,127}));
  connect(C_1s.u1, C_1a.u1) annotation (Line(points={{-42,-38},{-60,-38},{-60,16},
          {-42,16}}, color={0,0,127}));
  connect(R_T.y, m_s.u2) annotation (Line(points={{-69,-44},{-56,-44},{-56,-76},
          {-42,-76}}, color={0,0,127}));
  connect(C_1a.u2, m_s.u2) annotation (Line(points={{-42,4},{-56,4},{-56,-76},{-42,
          -76}}, color={0,0,127}));
  connect(m_a.u2, m_s.u2) annotation (Line(points={{-42,-22},{-56,-22},{-56,-76},
          {-42,-76}}, color={0,0,127}));
  connect(C_1s.u2, m_s.u2) annotation (Line(points={{-42,-50},{-56,-50},{-56,-76},
          {-42,-76}}, color={0,0,127}));
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow across a bank of round tubes, from Grimison's correlation [Grimison1937]. The range of validity and a figure of the pitches are on the page of the function <code>Nu_Grimison_FlowAcrossTubeBanks</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The velocity is taken as the one in front of the bank and is scaled up to the gap between the tubes. The flow area of the geometry therefore has to be the frontal area without tubes.</li>
<li>The constants are tabulated for <code>S_T/D</code> from 1.25 to 3, and for <code>S_L/D</code> from 1.25 to 3 (aligned) or 0.6 to 3 (staggered). Outside, the value at the edge of the table is used, with no message as long as the tubes do not touch.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>S_T</code>: with the default, the tubes touch and the run stops with a message.</li>
<li>Set <code>S_L</code> too: the default is the tube diameter, and with it the run gives a warning. Aligned tubes then touch in the direction of flow, and the value at the edge of the table is used.</li>
</ul>
<h4>References</h4>
<p>[Grimison1937] Grimison, E. D. <i>Correlation and Utilization of New Data on Flow Resistance and Heat Transfer for Cross Flow of Gases over Tube Banks</i>. Transactions of the ASME 59, 583-594, 1937. https://doi.org/10.1115/1.4020557</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/FlowAcrossTubeBundles_Grimison.html\">Heat transfer across a tube bank (Grimison)</a> (web page).</p>
</html>"));
end FlowAcrossTubeBundles_Grimison;
