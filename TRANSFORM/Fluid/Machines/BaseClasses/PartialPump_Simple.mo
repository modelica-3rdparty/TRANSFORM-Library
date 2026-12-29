within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialPump_Simple "Base model for pumps with a flow connector at both ports"
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  Interfaces.FluidPort_Flow  port_a(
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    h_outflow(start=h_a_start)) "Inlet (suction) port" annotation (Placement(
        transformation(extent={{-120,-20},{-80,20}},rotation=0),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  // No start pressure at the outlet port: it is the pressure of the volume beside it and would replace the start value of that volume
  Interfaces.FluidPort_Flow port_b(
    redeclare package Medium = Medium,
    m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0)) "Outlet (discharge) port" annotation (Placement(
        transformation(extent={{80,-20},{120,20}},rotation=0),
        iconTransformation(extent={{90,-10},{110,10}})));

  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium properties" annotation (choicesAllMatching=true);

  parameter Real nParallel = 1 "# of parallel components";

  parameter Medium.AbsolutePressure p_a_start=Medium.p_default
    "Pressure at port a" annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Medium.AbsolutePressure p_b_start=p_a_start "Pressure at port b"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "= true to start from T_b_start, false from h_b_start"
    annotation (Evaluate=true, Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter Medium.Temperature T_a_start=Medium.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter Medium.Temperature T_b_start=T_a_start "Temperature at port b"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter Medium.SpecificEnthalpy h_a_start=Medium.specificEnthalpy_pTX(
      p_a_start,
      T_a_start,
      X_start) "Specific enthalpy at port a" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter Medium.SpecificEnthalpy h_b_start=Medium.isentropicEnthalpy(
      p_b_start, Medium.setState_phX(
      p_a_start,
      h_a_start,
      X_start)) "Specific enthalpy at port b" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter Medium.MassFraction X_start[Medium.nX]=Medium.X_default
    "Mass fractions m_i/m" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Mass Fractions",
      enable=Medium.nXi > 0));
  parameter Medium.ExtraProperty C_start[Medium.nC](quantity=Medium.extraPropertiesNames)=
       fill(0, Medium.nC) "Trace substances" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
  parameter Medium.MassFlowRate m_flow_start=0 "Mass flow rate through all pumps" annotation (
      Dialog(tab="Initialization", group="Start Value: Mass Flow Rate"));

  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Advanced"), Evaluate=true);

  SItf.NonDim eta_is "Ideal over actual enthalpy rise, negative where only one of them is a rise";
  Medium.ThermodynamicState state_a "State of the fluid arriving at port_a";
  Medium.ThermodynamicState state_b "State of the fluid arriving at port_b";
  SI.PressureDifference dp(start=p_b_start-p_a_start) "Pressure rise";
  SI.MassFlowRate m_flow(start=m_flow_start/nParallel) "Mass flow rate of one pump";
  Medium.SpecificEnthalpy dh_ideal "Ideal enthalpy rise";
  Medium.SpecificEnthalpy dh
    "Enthalpy rise without that from the optional ports";
  SI.Power W "Shaft power of one pump";
  SI.Power W_ideal=dh_ideal*m_flow "Hydraulic power of one pump";
  SI.Power Ub "Energy balance";

  parameter SI.Volume V(min=0)=0
    "Fluid volume of all nParallel pumps; 0 for no storage"
    annotation (Evaluate=true, Dialog(group="Inputs"));
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
  parameter SI.SpecificEnthalpy dh_small=1e-3
    "eta_is is reported as 0 where |dh| is at most this value"
    annotation (Dialog(tab="Advanced"));

  Medium.BaseProperties medium(
    preferredMediumStates=V > 0,
    p(start=p_b_start),
    h(start=if use_T_start then Medium.specificEnthalpy_pTX(p_b_start, T_b_start, X_start) else h_b_start),
    T(start=if use_T_start then T_b_start else Medium.temperature_phX(p_b_start, h_b_start, X_start)),
    Xi(start=X_start[1:Medium.nXi]))
    "Fluid held in the pump, at the port_b pressure (V > 0); at p_b_start and h_b_start without storage";
  Medium.SpecificEnthalpy h_V=medium.h
    "Specific enthalpy of the fluid held in the pump (V > 0)";
  SI.Mass m "Mass of the fluid held in the pump";
  SI.InternalEnergy U "Internal energy of the fluid held in the pump";
  SI.Power W_lost
    "Shaft power not given to the fluid where the enthalpy rise or the power is regularized (V = 0); 0 with V > 0";
  SI.Mass mXi[Medium.nXi] "Species masses of the fluid held in the pump";
  SItf.ExtraProperty C[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_start)
    "Trace substances of the fluid held in the pump, mass-specific (V > 0); C_start without storage";
  SItf.ExtraPropertyExtrinsic mC[Medium.nC] "Trace substances of the fluid held in the pump";
  SI.HeatFlowRate Q_lost
    "Heat from heatPort not given to the fluid near zero flow (V = 0)";
  SItf.ExtraPropertyFlowRate mC_lost[Medium.nC]
    "Trace substances not given to the fluid near zero flow (V = 0)";

  // Optional ports
  parameter Boolean use_HeatPort=false "= true to add a heat port (heatPort)"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Optional ports"));
  parameter Boolean use_TraceMassPort=false
    "= true to add a trace-substance port (traceMassPort)"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Optional ports"));
  // Unitless as in the volumes (SimpleVolume): C is per kg of fluid, so with a molar mass unit the
  // port's equations fail Dymola's pedantic unit check
  parameter Real MMs[Medium.nC]=fill(1, Medium.nC)
    "Conversion from fluid mass-specific value to moles (e.g., molar mass [kg/mol] or Avogadro's number [atoms/mol])"
    annotation (Dialog(tab="Advanced", group="Optional ports", enable=use_TraceMassPort));
  parameter Boolean use_FluidPorts=false
    "= true to add extra fluid ports (fluidPorts), needs V > 0"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Optional ports"));
  parameter Integer nFluidPorts=0 "# of extra fluid ports"
    annotation(Dialog(connectorSizing=true));
  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=if V > 0 then medium.T else
        Modelica.Fluid.Utilities.regStep(m_flow,
        Medium.temperature(Medium.setState_phX(port_b.p, port_b.h_outflow, port_b.Xi_outflow)),
        Medium.temperature(Medium.setState_phX(port_a.p, port_a.h_outflow, port_a.Xi_outflow)),
        m_flow_band), Q_flow=Q_flow_internal) if use_HeatPort
    "Heat into the fluid held in the pump (V > 0) or into the fluid leaving it (V = 0)"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}}),
        iconTransformation(extent={{-10,-70},{10,-50}})));
  HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(
    nC=Medium.nC,
    C=(if V > 0 then C .* medium.d else Modelica.Fluid.Utilities.regStep(m_flow,
      port_b.C_outflow .* Medium.density(Medium.setState_phX(port_b.p, port_b.h_outflow,
      port_b.Xi_outflow)),
      port_a.C_outflow .* Medium.density(Medium.setState_phX(port_a.p, port_a.h_outflow,
      port_a.Xi_outflow)),
      m_flow_band)) ./ MMs,
    n_flow=mC_flow_internal ./ MMs) if use_TraceMassPort
    "Trace substances into the fluid held in the pump (V > 0) or into the fluid leaving it (V = 0)"
    annotation (Placement(transformation(extent={{30,-50},{50,-30}}),
        iconTransformation(extent={{30,-50},{50,-30}})));
  Interfaces.FluidPort_State fluidPorts[nFluidPorts](redeclare each package Medium = Medium)
    if use_FluidPorts
    "Extra fluid ports at the fluid held in the pump"
    annotation (Placement(transformation(extent={{-50,-50},{-30,-30}}),
        iconTransformation(extent={{-50,-50},{-30,-30}})));

  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
protected
  parameter SI.MassFlowRate m_flow_band(min=0)=0
    "Without storage (V = 0) the heat and trace substances of the optional ports are regularized where |m_flow| is below this value; the extending classes set it to their m_flow_small";
  SI.HeatFlowRate Q_flow_internal "Heat flow rate in through heatPort (0 without it)";
  SItf.ExtraPropertyFlowRate mC_flow_internal[Medium.nC]
    "Trace substance flow rates in through traceMassPort (0 without it)";
  // Rises without storage: |m_flow| below m_flow_band is replaced by the C1 quadratic
  // >= m_flow_band/2 that the extending classes use for the shaft power, so they stay finite at
  // zero flow. They are 0 when the port is off, and the bound is written inline, not as a
  // variable of its own: such a variable, though unused, moved an OpenModelica result with the
  // ports off (TRANSFORMTest's Pump_FourQuadrant_PumpingSystem).
  Medium.SpecificEnthalpy dh_Q=if use_HeatPort and not V > 0 then Q_flow_internal/(nParallel*
    noEvent(if abs(m_flow) >= m_flow_band then abs(m_flow) else (m_flow^2/m_flow_band +
    m_flow_band)/2)) else 0 "Enthalpy rise from heatPort (V = 0)";
  SItf.ExtraProperty dC[Medium.nC]=if use_TraceMassPort and not V > 0 then mC_flow_internal/(
    nParallel*noEvent(if abs(m_flow) >= m_flow_band then abs(m_flow) else (m_flow^2/m_flow_band
     + m_flow_band)/2)) else zeros(Medium.nC) "Trace substance rise from traceMassPort (V = 0)";
  // With storage the held fluid's rise also carries the heat from heatPort and what enters
  // through fluidPorts; dh leaves this out, so that eta_is = dh_ideal/dh is the pump's own. Per
  // unit of flow through the pump, regularized as dh_Q; 0 without the ports. An outflow through a
  // fluid port leaves at medium.h and adds nothing.
  Medium.SpecificEnthalpy dh_ports=if (use_HeatPort or use_FluidPorts) and V > 0 then (
    Q_flow_internal + H_flow_fluidPorts - m_flow_fluidPorts*medium.h)/(nParallel*noEvent(if abs(
    m_flow) >= m_flow_band then abs(m_flow) else (m_flow^2/m_flow_band + m_flow_band)/2)) else 0
    "Rise of the held fluid from heatPort and fluidPorts (V > 0), left out of dh";
  SItf.ExtraPropertyExtrinsic mC_scaled[Medium.nC]
    "Trace substances held, over Medium.C_nominal";

  // The fluid ports are conditional, so they appear in connect equations only. They are
  // connected to a conditional FluidPortsState, which sets them to the held fluid's state and
  // sums what flows in; the sums reach the balances through protected inputs, set to 0 without the
  // ports (Modelica.Fluid's pattern for conditional inputs). An array of one adapter per port is
  // not used: Dymola does not translate a zero-sized array of models (nFluidPorts = 0).
  model FluidPortsState
    "Fluid ports at a given state, with the sums of the mass, enthalpy, species and trace flows in through them"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
      "Medium in the component";
    parameter Integer nPorts=0 "Number of ports";
    Interfaces.FluidPort_State ports[nPorts](redeclare each package Medium = Medium);
    input SI.AbsolutePressure p "Pressure at the ports";
    input Medium.SpecificEnthalpy h "Specific enthalpy of the fluid leaving through the ports";
    input Medium.MassFraction Xi[Medium.nXi]
      "Mass fractions of the fluid leaving through the ports";
    input SItf.ExtraProperty C[Medium.nC]
      "Trace substances of the fluid leaving through the ports";
    Modelica.Blocks.Interfaces.RealOutput m_flow(unit="kg/s")
      "Mass flow rate in through the ports";
    Modelica.Blocks.Interfaces.RealOutput H_flow(unit="W")
      "Enthalpy flow rate in through the ports";
    Modelica.Blocks.Interfaces.RealOutput mXi_flow[Medium.nXi](each unit="kg/s")
      "Species mass flow rates in through the ports";
    Modelica.Blocks.Interfaces.RealOutput mC_flow[Medium.nC](each unit="1/s")
      "Trace substance flow rates in through the ports";
  equation
    for i in 1:nPorts loop
      ports[i].p = p;
      ports[i].h_outflow = h;
      ports[i].Xi_outflow = Xi;
      ports[i].C_outflow = C;
    end for;
    m_flow = sum(ports[i].m_flow for i in 1:nPorts);
    H_flow = sum(semiLinear(ports[i].m_flow, inStream(ports[i].h_outflow), h) for i in 1:nPorts);
    mXi_flow = {sum(semiLinear(ports[i].m_flow, inStream(ports[i].Xi_outflow[k]), Xi[k]) for i in
      1:nPorts) for k in 1:Medium.nXi};
    mC_flow = {sum(semiLinear(ports[i].m_flow, inStream(ports[i].C_outflow[k]), C[k]) for i in
      1:nPorts) for k in 1:Medium.nC};
  end FluidPortsState;
  FluidPortsState fluidPortsState(
    redeclare package Medium = Medium,
    nPorts=nFluidPorts,
    p=medium.p,
    h=medium.h,
    Xi=medium.Xi,
    C=C) if use_FluidPorts;
  Modelica.Blocks.Interfaces.RealInput m_flow_fluidPorts(unit="kg/s")
    "Mass flow rate in through fluidPorts (0 without them)";
  Modelica.Blocks.Interfaces.RealInput H_flow_fluidPorts(unit="W")
    "Enthalpy flow rate in through fluidPorts (0 without them)";
  Modelica.Blocks.Interfaces.RealInput mXi_flow_fluidPorts[Medium.nXi](each unit="kg/s")
    "Species mass flow rates in through fluidPorts (0 without them)";
  Modelica.Blocks.Interfaces.RealInput mC_flow_fluidPorts[Medium.nC](each unit="1/s")
    "Trace substance flow rates in through fluidPorts (0 without them)";
initial equation
  // The pressure of the held fluid is port_b's, set by the circuit, so it has no initial equation;
  // the held fluid starts at T_b_start (use_T_start = true) or at h_b_start, X_start and C_start
  if V > 0 then
    if massDynamics == Dynamics.FixedInitial then
      medium.Xi = X_start[1:Medium.nXi];
      C = C_start;
    elseif massDynamics == Dynamics.SteadyStateInitial then
      der(medium.Xi) = zeros(Medium.nXi);
      der(mC) = zeros(Medium.nC);
    end if;
    if energyDynamics == Dynamics.FixedInitial then
      if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates ==
          IndependentVariables.phX then
        medium.h = if use_T_start then Medium.specificEnthalpy_pTX(p_b_start, T_b_start, X_start) else h_b_start;
      else
        medium.T = if use_T_start then T_b_start else Medium.temperature_phX(p_b_start, h_b_start, X_start);
      end if;
    elseif energyDynamics == Dynamics.SteadyStateInitial then
      if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates ==
          IndependentVariables.phX then
        der(medium.h) = 0;
      else
        der(medium.T) = 0;
      end if;
    end if;
  end if;
equation
  // Port states
  state_a = Medium.setState_phX(
    port_a.p,
    inStream(port_a.h_outflow),
    inStream(port_a.Xi_outflow));
  state_b = Medium.setState_phX(
    port_b.p,
    inStream(port_b.h_outflow),
    inStream(port_b.Xi_outflow));

  // Pressure relations
  dp = port_b.p - port_a.p;

  // Optional ports
  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;
  if not use_TraceMassPort then
    mC_flow_internal = zeros(Medium.nC);
  end if;
  assert(not use_FluidPorts or V > 0,
    "use_FluidPorts = true needs a fluid volume, V > 0: the extra fluid ports (fluidPorts) are at the fluid held in the pump");
  connect(fluidPorts, fluidPortsState.ports);
  connect(fluidPortsState.m_flow, m_flow_fluidPorts);
  connect(fluidPortsState.H_flow, H_flow_fluidPorts);
  connect(fluidPortsState.mXi_flow, mXi_flow_fluidPorts);
  connect(fluidPortsState.mC_flow, mC_flow_fluidPorts);
  if not use_FluidPorts then
    m_flow_fluidPorts = 0;
    H_flow_fluidPorts = 0;
    mXi_flow_fluidPorts = zeros(Medium.nXi);
    mC_flow_fluidPorts = zeros(Medium.nC);
  end if;

  // Mass balance equations
  mXi = m*medium.Xi;
  mC = m*C;
  mC = mC_scaled .* Medium.C_nominal;
  if V > 0 then
    // The stored fluid is at the port_b pressure, with its own composition and trace substances
    medium.p = port_b.p;
    m = V*medium.d;
    U = m*medium.u;
    if massDynamics == Dynamics.SteadyState then
      port_a.m_flow + port_b.m_flow + m_flow_fluidPorts = 0;
      zeros(Medium.nXi) = port_a.m_flow*actualStream(port_a.Xi_outflow) + port_b.m_flow*
        actualStream(port_b.Xi_outflow) + mXi_flow_fluidPorts;
      zeros(Medium.nC) = port_a.m_flow*actualStream(port_a.C_outflow) + port_b.m_flow*
        actualStream(port_b.C_outflow) + mC_flow_internal + mC_flow_fluidPorts;
    else
      der(m) = port_a.m_flow + port_b.m_flow + m_flow_fluidPorts;
      der(mXi) = port_a.m_flow*actualStream(port_a.Xi_outflow) + port_b.m_flow*
        actualStream(port_b.Xi_outflow) + mXi_flow_fluidPorts;
      // C is the state: see TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume
      m*der(C) + C*der(m) = port_a.m_flow*actualStream(port_a.C_outflow) + port_b.m_flow*
        actualStream(port_b.C_outflow) + mC_flow_internal + mC_flow_fluidPorts;
    end if;
  else
    // Not used without storage: fixed at the start values, apart from the ports
    medium.p = p_b_start;
    medium.h = h_b_start;
    medium.Xi = X_start[1:Medium.nXi];
    C = C_start;
    m = 0;
    U = 0;
    port_a.m_flow + port_b.m_flow + m_flow_fluidPorts = 0;
  end if;

  // Enthalpy relations (the efficiency eta_is is defined in the extending classes)
  dh_ideal = dp/Medium.density(state_a);

  // Energy balance
  Ub = port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow*
    actualStream(port_b.h_outflow) + W*nParallel + Q_flow_internal - Q_lost +
    H_flow_fluidPorts;
  if V > 0 then
    if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
      0 = Ub;
    else
      // Also with a steady energy balance: see TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume
      der(U) = Ub;
    end if;
    W_lost = 0;
    Q_lost = 0;
    mC_lost = zeros(Medium.nC);
  else
    // The extending classes give dh and W, regularized near zero flow (Ub then equals W_lost);
    // the heat and trace substances of the optional ports go into the fluid leaving, regularized
    // in the same way
    W_lost = W*nParallel - abs(m_flow)*nParallel*dh;
    Q_lost = if use_HeatPort then Q_flow_internal - abs(m_flow)*nParallel*dh_Q else 0;
    mC_lost = if use_TraceMassPort then mC_flow_internal - abs(m_flow)*nParallel*dC else zeros(
      Medium.nC);
  end if;

  // Fluid Port Boundary Conditions
  m_flow = port_a.m_flow/nParallel;
  if V > 0 then
    port_a.h_outflow = medium.h;
    port_b.h_outflow = medium.h;
    dh = medium.h - noEvent(if port_a.m_flow >= 0 then inStream(port_a.h_outflow) else inStream(port_b.h_outflow))
       - dh_ports "Rise over the inlet less that from the optional ports, an output only";
    port_a.Xi_outflow = medium.Xi;
    port_b.Xi_outflow = medium.Xi;
    port_a.C_outflow = C;
    port_b.C_outflow = C;
  else
    port_a.h_outflow = inStream(port_b.h_outflow) + dh + dh_Q;
    port_b.h_outflow = inStream(port_a.h_outflow) + dh + dh_Q;
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow) + dC;
    port_b.C_outflow = inStream(port_a.C_outflow) + dC;
  end if;

  annotation (
    defaultComponentName="pump",
    Icon(graphics={
        Polygon(
          points={{-104,38},{-104,38}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,0,255}),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName)),
        Rectangle(
          extent={{-80,30},{-40,-30}},
          lineColor={0,0,0},
          fillColor={0,127,255},
          fillPattern=FillPattern.HorizontalCylinder),
        Rectangle(
          extent={{-2,60},{80,0}},
          lineColor={0,0,0},
          fillColor={0,127,255},
          fillPattern=FillPattern.HorizontalCylinder),
        Ellipse(
          extent={{60,60},{-60,-60}},
          lineColor={0,0,0},
          fillColor={0,128,255},
          fillPattern=FillPattern.Sphere),
        Polygon(
          points={{-20,20},{-20,-22},{30,0},{-20,20}},
          lineColor={0,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={255,255,255})}),
    Documentation(info="<html>
<p>Base of <code>Pump_Controlled</code>, <code>Pump_Mechanical</code>, the two <code>TurboPump</code> classes and <code>Pump_FourQuadrant</code>. The shaft power and torque are those of one pump; the fluid takes <code>nParallel</code> times that power.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Without a volume (<code>V = 0</code>) the outlet temperature is not physical below <code>m_flow_small</code> in a pump with a given shaft power (the <code>TurboPump</code> classes, <code>Pump_FourQuadrant</code>, or <code>use_powerCharacteristic = true</code>): the enthalpy rise is limited there, and <code>W_lost</code> shows the power that the flow does not carry. The same holds in every pump for heat and trace substances from the optional ports (<code>Q_lost</code>, <code>mC_lost</code>).</li>
<li>With <code>m_flow_small = 0</code>, also the result of a zero <code>m_flow_nominal</code>, a pump with a given shaft power needs a volume to pass zero flow.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>V</code> to the pump's fluid volume when the flow can stop or reverse and the temperature matters.</li>
<li>With a volume, the <code>port_b</code> pressure becomes a state: connect <code>port_b</code> to a flow element, not directly to a volume.</li>
<li>With a volume, the energy balance is steady only when both <code>energyDynamics</code> and <code>massDynamics</code> are <code>SteadyState</code>.</li>
<li>Connect each of the extra fluid ports to one component only.</li>
<li>Set <code>dp_nominal</code>, <code>m_flow_nominal</code> and <code>d_nominal</code>. Their defaults follow the start values (in <code>Pump_FourQuadrant</code> only that of <code>d_nominal</code>), so a new start value would change the pump.</li>
</ul>
</html>", revisions="<html>
<ul>
<li><i>20 Apr 2005</i>
    by Francesco Casella:<br>
       First release.</li>
<li><i>5 Oct 2011</i>
    by Francesco Casella:<br>
       Small changes in alias variables.</li>
</ul>
</html>"));
end PartialPump_Simple;
