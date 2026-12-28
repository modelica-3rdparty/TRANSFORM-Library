within TRANSFORM.Fluid.Volumes;
model DumpTank "Tank with a liquid level, filled at the liquid surface"
  import Modelica.Fluid.Types.Dynamics;
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluid;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a(
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0))
    "Fluid port a at the liquid surface (design inlet)"
    annotation (Placement(transformation(extent={{-20,60},{20,100}}, rotation=0),
        iconTransformation(extent={{-10,74},{10,94}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_State port_b(
    redeclare package Medium = Medium,
    m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0))
    "Fluid port b at the tank bottom (design outlet)"
    annotation (Placement(transformation(extent={{-20,-100},{20,-60}}, rotation=
           0), iconTransformation(extent={{-10,-94},{10,-74}})));
  parameter SI.Area A "Cross-sectional area";
  parameter SI.Volume V0=0 "Volume at zero level";
  input SI.Pressure p_surface=p_start "Liquid surface/gas pressure"
    annotation (Dialog(group="Inputs"));
  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction"
    annotation (Dialog(tab="Advanced"));
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  final parameter Dynamics substanceDynamics=massDynamics
    "Formulation of substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration" annotation(Dialog(tab="Advanced"));
  // Initialization
  parameter SI.Pressure p_start=1e5 "Start pressure" annotation (Dialog(tab="Initialization"));
  parameter SI.Length level_start "Start level"
    annotation (Dialog(tab="Initialization"));
  parameter Boolean use_T_start=true "= true to start from T_start, false from h_start" annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature T_start=293.15 "Start temperature"
    annotation (Dialog(tab="Initialization",enable=use_T_start));
  parameter SI.SpecificEnthalpy h_start = Medium.specificEnthalpy_pTX(p_start,T_start,X_start) "Start specific enthalpy"
    annotation (Dialog(tab="Initialization",enable=not use_T_start));
  parameter SI.MassFraction X_start[Medium.nX]=Medium.X_default "Mass fraction"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SItf.ExtraProperty C_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
  SI.Length level(start=level_start, stateSelect=if massDynamics == Dynamics.SteadyState then StateSelect.avoid else StateSelect.prefer)
    "Liquid level";
  SI.Volume V "Liquid volume";
  SI.Mass m(start=m_start) "Liquid mass";
  SI.InternalEnergy U(start=m_start*Medium.specificInternalEnergy(state_start)) "Liquid internal energy";
  Medium.SpecificEnthalpy h(start=h_start, stateSelect=if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState
         and (traceDynamics == Dynamics.SteadyState or Medium.nC == 0) then StateSelect.default else StateSelect.prefer)
    "Specific enthalpy";
  Medium.AbsolutePressure p(start=p_start) "Pressure at half of the liquid level";
  Medium.ThermodynamicState state=Medium.setState_phX(p_surface, h,Xi)
    "Thermodynamic state";
  Medium.Density d=Medium.density(state) "Density";
  Medium.Temperature T = Medium.temperature(state) "Temperature";
  SI.Mass mXi[Medium.nXi](start=m_start*X_start[1:Medium.nXi]) "Species mass";
  SI.MassFraction Xi[Medium.nXi](each stateSelect=if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState
         and (traceDynamics == Dynamics.SteadyState or Medium.nC == 0) then StateSelect.default else StateSelect.prefer, start=X_start[1:Medium.nXi])
    "Structurally independent mass fractions";
  SItf.ExtraPropertyExtrinsic mC[Medium.nC] "Trace substance extrinsic value";
  SItf.ExtraProperty C[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=
        C_start) "Trace substance mass-specific value";
  // Mass Balance
  SI.MassFlowRate mb=port_a.m_flow + port_b.m_flow
    "Net mass flow rate into the tank";
  // Energy Balance
  SI.HeatFlowRate Ub=port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow
      *actualStream(port_b.h_outflow) + Q_flow_internal + Q_gen
    "Net energy flow rate into the tank";
  // Species Balance
  SI.MassFlowRate mXib[Medium.nXi]={port_a.m_flow*actualStream(port_a.Xi_outflow[
      i]) + port_b.m_flow*actualStream(port_b.Xi_outflow[i]) for i in 1:Medium.nXi}
    "Net species mass flow rates into the tank";
  // Trace Balance
  SItf.ExtraPropertyFlowRate mCb[Medium.nC]={port_a.m_flow*actualStream(port_a.C_outflow[
      i]) + port_b.m_flow*actualStream(port_b.C_outflow[i]) + mC_gen[i] +
      mC_flow_internal[i] for i in 1:Medium.nC}
    "Net trace substance flow rates into the tank";
  parameter Boolean use_HeatPort=false "= true to add a heat port"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"), Evaluate=true);
  input SI.HeatFlowRate Q_gen=0 "Internal heat generation"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"));
  parameter Boolean use_TraceMassPort=false "= true to add a trace mass port"
    annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"), Evaluate=true);
  parameter Real MMs[Medium.nC]=fill(1, Medium.nC)
    "Molar mass [kg/mol], or atoms per mole if C counts atoms" annotation (Dialog(
      tab="Advanced",
      group="Trace Mass Transfer",
      enable=use_TraceMassPort));
  input SItf.ExtraPropertyFlowRate mC_gen[Medium.nC]=fill(0, Medium.nC)
    "Internal trace mass generation"
    annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"));
  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=T, Q_flow=Q_flow_internal) if use_HeatPort "Heat port at the liquid temperature" annotation (
      Placement(transformation(extent={{74,-10},{94,10}}), iconTransformation(
          extent={{74,-10},{94,10}})));
  HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(
    nC=Medium.nC,
    C=C .* d ./ MMs,
    n_flow=mC_flow_internal ./ MMs) if use_TraceMassPort "Trace substance port at the liquid concentration" annotation (Placement(
        transformation(extent={{50,-70},{70,-50}}), iconTransformation(extent={{
            50,-70},{70,-50}})));
  // Visualization
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
protected
  // A tool may take m, U and mXi as states instead of level, h and Xi: they need the same start.
  final parameter Medium.ThermodynamicState state_start=Medium.setState_phX(p_start, h_start, X_start) "State of the liquid at the start";
  final parameter SI.Mass m_start=(V0 + A*level_start)*Medium.density(state_start) "Mass at the start";
  SI.HeatFlowRate Q_flow_internal;
  SItf.ExtraPropertyFlowRate mC_flow_internal[Medium.nC];
initial equation
  // Mass Balance
  if massDynamics == Dynamics.FixedInitial then
    level = level_start;
  elseif massDynamics == Dynamics.SteadyStateInitial then
    der(level) = 0;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.FixedInitial then
    h = h_start;
  elseif energyDynamics == Dynamics.SteadyStateInitial then
    der(h) = 0;
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.FixedInitial then
    Xi = X_start[1:Medium.nXi];
  elseif substanceDynamics == Dynamics.SteadyStateInitial then
    der(Xi) = zeros(Medium.nXi);
  end if;
  // Trace Balance
  if traceDynamics == Dynamics.FixedInitial then
    C = C_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(mC) = zeros(Medium.nC);
  end if;
equation
  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;
  if not use_TraceMassPort then
    mC_flow_internal = zeros(Medium.nC);
  end if;
  // Total Quantities
  assert(V > -1e-6*A, "The tank is empty: more liquid has left it than it held. Stop the outflow before, or start with more liquid.");
  V = V0 + A*level;
  m = V*d;
  U = m*Medium.specificInternalEnergy(state);
  p = p_surface + d*g_n*0.5*level;
  mXi = m*Xi;
  mC = m*C;
  // Mass Balance
  if massDynamics == Dynamics.SteadyState then
    0 = mb;
  else
    der(m) = mb;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    0 = Ub;
  elseif massDynamics == Dynamics.SteadyState then
    // Not der(U): the level can change with the pressures, although the balance of the mass is steady
    // With singleState u does not follow the pressure, but h may
    m*der(if Medium.singleState then Medium.specificInternalEnergy(state) else h) = Ub + (if Medium.singleState then 0 else V*der(
      p_surface));
  else
    // Also with a steady energy balance: a tank whose mass changes stores energy.
    // Work of the liquid surface, d*(h - u)*der(V): p*der(V), but with singleState u does not follow p.
    der(U) = Ub - (if Medium.singleState then d*(h - Medium.specificInternalEnergy(state)) else p_surface)*der(V);
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.SteadyState then
    zeros(Medium.nXi) = mXib;
  else
    der(mXi) = mXib;
  end if;
  // Trace Balance. Steady only with a steady mass: see BaseClasses.PartialVolume
  if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    zeros(Medium.nC) = mCb;
  elseif massDynamics == Dynamics.SteadyState then
    der(mC) = mCb;
  else
    // C is the state: see BaseClasses.PartialVolume
    m*der(C) + C*der(m) = mCb;
  end if;
  // Boundary Conditions
  port_a.p = p_surface;
  port_b.p = p_surface + d*g_n*level;
  port_a.h_outflow = h;
  port_b.h_outflow = h;
  port_a.Xi_outflow = Xi;
  port_b.Xi_outflow = Xi;
  port_a.C_outflow = C;
  port_b.C_outflow = C;
  annotation (defaultComponentName="tank",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(
          extent={{-85,85},{85,-85}},
          fillColor={0,128,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-85,-85},{85,85}},
          pattern=LinePattern.None,
          lineColor={135,135,135},
          fillColor={255,255,255},
          fillPattern=FillPattern.Sphere,
          startAngle=0,
          endAngle=180),
        Text(
          extent={{-150,20},{150,-20}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName),
          origin={-111,0},
          rotation=90)}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}})),
    Documentation(info="<html>
<p>Liquid tank under a cover gas that is filled at the liquid surface: <code>port_a</code> is at <code>p_surface</code> whatever the level is, and <code>port_b</code>, at the bottom, adds the liquid head. <code>ExpansionTank</code> has both ports at the bottom; its limits apply here too.</p>
<h4>Use</h4>
<ul>
<li>When <code>port_b</code> connects directly to a component that holds a pressure, start the tank as the page of <code>ExpansionTank</code> says, but with <code>energyDynamics=FixedInitial</code>: here <code>massDynamics</code> alone fixes the level and not the temperature.</li>
<li>The energy balance is steady only when both <code>energyDynamics</code> and <code>massDynamics</code> are <code>SteadyState</code>. A tank whose mass can change stores energy also with <code>energyDynamics=SteadyState</code>, which then only leaves the start temperature free. The same holds for <code>traceDynamics</code> and the trace substances.</li>
<li>With <code>massDynamics=SteadyState</code> the flows balance and the level follows from the pressure at <code>port_b</code>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/DumpTank.html\">Tanks with a liquid level</a> (web page).</p>
</html>"));
end DumpTank;
