within TRANSFORM.Fluid.Machines;
model TurboPump_homologouscurves "Shaft-driven four-quadrant pump model with homologous curves"

  extends BaseClasses.PartialTurboPump;

  SItf.NonDim v(start=V_flow_start/V_flow_nominal) "Relative flow V_flow_a/V_flow_nominal";
  SItf.NonDim alpha "Relative speed omega/omega_nominal";
  SItf.NonDim h "Relative head head/head_nominal";
  SItf.NonDim beta "Relative torque tau/tau_nominal";
  SItf.NonDim gamma "Density ratio d_a/d_nominal";

  final parameter SI.Torque tau_nominal = Modelica.Constants.g_n*d_nominal*
      head_nominal*V_flow_nominal/(eta_nominal*omega_nominal)
    "Rated shaft torque";
  parameter SI.Efficiency eta_nominal = 0.8 "Rated efficiency";
  SItf.NonDim eta_actual
    "Hydraulic power V_flow_a*dp over shaft power, 0 at zero shaft power, negative where the two differ in sign";
  SItf.NonDim eta_curve
    "The same from the curves, 0 at zero shaft power";
  SI.Angle a_tan "Angle atan2(v, alpha)";
  Integer region "Octant of the operating point";

  replaceable model HomoSet =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Radial                 constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.PartialHomoSet "Four-quadrant set as homologous curves, by default that of a radial pump" annotation(choicesAllMatching=true);

    HomoSet homoSet "Four-quadrant set as homologous curves";

  Modelica.Blocks.Tables.CombiTable1Dv HVN(table=homoSet.table_HVN) "Head table over alpha/v, normal pumping"
    annotation (Placement(transformation(extent={{50,-74},{70,-54}})));
  Modelica.Blocks.Tables.CombiTable1Dv HAD(table=homoSet.table_HAD) "Head table over v/alpha, reverse flow"
    annotation (Placement(transformation(extent={{-20,-74},{-40,-54}})));
  Modelica.Blocks.Tables.CombiTable1Dv HVD(table=homoSet.table_HVD) "Head table over alpha/v, reverse flow"
    annotation (Placement(transformation(extent={{20,-74},{40,-54}})));
  Modelica.Blocks.Tables.CombiTable1Dv HAT(table=homoSet.table_HAT) "Head table over v/alpha, turbine"
    annotation (Placement(transformation(extent={{-20,-100},{-40,-80}})));
  Modelica.Blocks.Tables.CombiTable1Dv HVR(table=homoSet.table_HVR) "Head table over alpha/v, reverse rotation"
    annotation (Placement(transformation(extent={{50,-100},{70,-80}})));
  Modelica.Blocks.Tables.CombiTable1Dv HAR(table=homoSet.table_HAR) "Head table over v/alpha, reverse rotation"
    annotation (Placement(transformation(extent={{-50,-100},{-70,-80}})));
  Modelica.Blocks.Tables.CombiTable1Dv HVT(table=homoSet.table_HVT) "Head table over alpha/v, turbine"
    annotation (Placement(transformation(extent={{20,-100},{40,-80}})));
  Modelica.Blocks.Tables.CombiTable1Dv HAN(table=homoSet.table_HAN) "Head table over v/alpha, normal pumping"
    annotation (Placement(transformation(extent={{-50,-74},{-70,-54}})));

  Modelica.Blocks.Sources.RealExpression alpha_v(y=noEvent(sign(v)*alpha/max(1e-6,
        abs(v)))) "Speed to flow ratio alpha/v"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Modelica.Blocks.Sources.RealExpression v_alpha(y=noEvent(sign(alpha)*v/max(1e-6,
        abs(alpha)))) "Flow to speed ratio v/alpha"
    annotation (Placement(transformation(extent={{10,-64},{-10,-44}})));
  Modelica.Blocks.Tables.CombiTable1Dv BVN(table=homoSet.table_BVN) "Torque table over alpha/v, normal pumping"
    annotation (Placement(transformation(extent={{50,-14},{70,6}})));
  Modelica.Blocks.Tables.CombiTable1Dv BAD(table=homoSet.table_BAD) "Torque table over v/alpha, reverse flow"
    annotation (Placement(transformation(extent={{-20,-14},{-40,6}})));
  Modelica.Blocks.Tables.CombiTable1Dv BVD(table=homoSet.table_BVD) "Torque table over alpha/v, reverse flow"
    annotation (Placement(transformation(extent={{20,-14},{40,6}})));
  Modelica.Blocks.Tables.CombiTable1Dv BAT(table=homoSet.table_BAT) "Torque table over v/alpha, turbine"
    annotation (Placement(transformation(extent={{-20,-40},{-40,-20}})));
  Modelica.Blocks.Tables.CombiTable1Dv BVR(table=homoSet.table_BVR) "Torque table over alpha/v, reverse rotation"
    annotation (Placement(transformation(extent={{50,-40},{70,-20}})));
  Modelica.Blocks.Tables.CombiTable1Dv BAR(table=homoSet.table_BAR) "Torque table over v/alpha, reverse rotation"
    annotation (Placement(transformation(extent={{-50,-40},{-70,-20}})));
  Modelica.Blocks.Tables.CombiTable1Dv BVT(table=homoSet.table_BVT) "Torque table over alpha/v, turbine"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  Modelica.Blocks.Tables.CombiTable1Dv BAN(table=homoSet.table_BAN) "Torque table over v/alpha, normal pumping"
    annotation (Placement(transformation(extent={{-50,-14},{-70,6}})));

equation

  v = V_flow_a/V_flow_nominal;
  alpha = omega/omega_nominal;
  h = head/head_nominal;
  beta = tau/tau_nominal;

  // Eight tables each, which meet with the same value: no events. Near rest an event of v < alpha can hold the
  // wrong table
  h = noEvent(if abs(v) < abs(alpha) then alpha^2*(if alpha >= 0 then (if v >= 0 then HAN.y[1] else HAD.y[1])
     else (if v >= 0 then HAR.y[1] else HAT.y[1])) else v^2*(if alpha >= 0 then (if v >= 0 then HVN.y[1] else
    HVD.y[1]) else (if v >= 0 then HVR.y[1] else HVT.y[1])))/homoSet.hCCF;
  beta = gamma*noEvent(if abs(v) < abs(alpha) then alpha^2*(if alpha >= 0 then (if v >= 0 then BAN.y[1] else BAD.y[1])
     else (if v >= 0 then BAR.y[1] else BAT.y[1])) else v^2*(if alpha >= 0 then (if v >= 0 then BVN.y[1] else
    BVD.y[1]) else (if v >= 0 then BVR.y[1] else BVT.y[1])))/homoSet.tCCF;

  a_tan = Modelica.Math.atan2(v, alpha);
  // 1e-6: the rated point (v = alpha) and zero flow lie beside the line between two octants, not on it, where the
  // number would change at every step
  region = min(8, integer(mod(a_tan*4/Modelica.Constants.pi + 1e-6, 8)) + 1);

  gamma = d_a/d_nominal;

  // Efficiencies, outputs only: finite at zero speed or zero torque (a locked rotor)
  eta_actual = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then V_flow_a*dp/(tau*omega) else 0);
  eta_curve = noEvent(if abs(alpha*beta) > Modelica.Constants.eps then v*h*gamma*eta_nominal/(alpha*beta) else 0);

  connect(alpha_v.y, HVD.u[1])
    annotation (Line(points={{11,-40},{14,-40},{14,-64},{18,-64}},
                                                 color={0,0,127}));
  connect(v_alpha.y, HAT.u[1])
    annotation (Line(points={{-11,-54},{-14,-54},{-14,-90},{-18,-90}},
                                                   color={0,0,127}));
  connect(v_alpha.y, HAD.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -64},{-18,-64}}, color={0,0,127}));
  connect(v_alpha.y, HAR.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -46},{-44,-46},{-44,-90},{-48,-90}}, color={0,0,127}));
  connect(v_alpha.y, HAN.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -46},{-44,-46},{-44,-64},{-48,-64}}, color={0,0,127}));
  connect(alpha_v.y, HVT.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-90},
          {18,-90}}, color={0,0,127}));
  connect(alpha_v.y, HVR.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-46},
          {44,-46},{44,-90},{48,-90}}, color={0,0,127}));
  connect(alpha_v.y, HVN.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-46},
          {44,-46},{44,-64},{48,-64}}, color={0,0,127}));
  connect(v_alpha.y, BAT.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -30},{-18,-30}}, color={0,0,127}));
  connect(v_alpha.y, BAD.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -4},{-18,-4}}, color={0,0,127}));
  connect(v_alpha.y, BAR.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -46},{-44,-46},{-44,-30},{-48,-30}}, color={0,0,127}));
  connect(v_alpha.y, BAN.u[1]) annotation (Line(points={{-11,-54},{-14,-54},{-14,
          -46},{-44,-46},{-44,-4},{-48,-4}}, color={0,0,127}));
  connect(alpha_v.y, BVD.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-4},
          {18,-4}}, color={0,0,127}));
  connect(alpha_v.y, BVT.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-30},
          {18,-30}}, color={0,0,127}));
  connect(alpha_v.y, BVR.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-46},
          {44,-46},{44,-30},{48,-30}}, color={0,0,127}));
  connect(alpha_v.y, BVN.u[1]) annotation (Line(points={{11,-40},{14,-40},{14,-46},
          {44,-46},{44,-4},{48,-4}}, color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The pump of <code>TurboPump</code>, with the four-quadrant set given as homologous curves: eight tables each for head and torque (<code>HomoSet</code>). Its limits and the choice of the set are described there; the nominal values, the volume, the optional ports and the behavior at zero flow in <code>BaseClasses.PartialPump_Simple</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>: by default they follow the start values, so a new start value would change the pump.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Machines/TurboPump_homologouscurves.html\">Pump with four-quadrant curves on a shaft</a> (web page).</p>
</html>"));
end TurboPump_homologouscurves;
