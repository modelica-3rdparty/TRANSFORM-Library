within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialPump_Simple
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  Interfaces.FluidPort_Flow  port_a(
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else -m_flow_start),
    h_outflow(start=h_a_start)) "high pressure port" annotation (Placement(
        transformation(extent={{-120,-20},{-80,20}},rotation=0),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  Interfaces.FluidPort_Flow port_b(
    redeclare package Medium = Medium,
    m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else m_flow_start),
    p(start=p_b_start)) "low pressure port" annotation (Placement(
        transformation(extent={{80,-20},{120,20}},rotation=0),
        iconTransformation(extent={{90,-10},{110,10}})));

  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium properties" annotation (choicesAllMatching=true);

  parameter Real nParallel = 1 "# of parallel components";

  parameter Medium.AbsolutePressure p_a_start=Medium.p_default
    "Pressure at port a" annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Medium.AbsolutePressure p_b_start=p_a_start "Pressure at port b"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "Use T_start if true, otherwise h_start"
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
  parameter Medium.MassFlowRate m_flow_start=0 "Mass flow rate" annotation (
      Dialog(tab="Initialization", group="Start Value: Mass Flow Rate"));

  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Advanced"), Evaluate=true);

  SI.Efficiency eta_is "Isentropic or aerodynamic efficiency";
  Medium.ThermodynamicState state_a;
  Medium.ThermodynamicState state_b;
  SI.PressureDifference dp(start=p_b_start-p_a_start) "Pressure change";
  SI.MassFlowRate m_flow(start=m_flow_start) "Mass flow rate";
  Medium.SpecificEnthalpy dh_ideal "Ideal enthalpy change";
  Medium.SpecificEnthalpy dh "Actual enthalpy change";
  SI.Power W "Pumping power required";
  SI.Power W_ideal=dh_ideal*m_flow "Ideal pumping power required";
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
    h(start=h_b_start),
    T(start=Medium.temperature_phX(p_b_start, h_b_start, X_start)),
    Xi(start=X_start[1:Medium.nXi]))
    "Fluid held in the pump, at the port_b pressure (V > 0); at the start values without storage";
  Medium.SpecificEnthalpy h_V=medium.h
    "Specific enthalpy of the fluid held in the pump (V > 0)";
  SI.Mass m "Mass of the fluid held in the pump";
  SI.InternalEnergy U "Internal energy of the fluid held in the pump";
  SI.Power W_lost
    "Shaft power not given to the fluid where the enthalpy rise is regularized (V = 0); 0 with V > 0";

  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
initial equation
  // The pressure of the held fluid is port_b's, set by the circuit, so it has no initial equation;
  // the held fluid starts at T_b_start (use_T_start = true) or at h_b_start
  if V > 0 then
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

  // Mass balance equations
  if V > 0 then
    // The stored fluid is at the port_b pressure; Xi and C pass through without storage
    medium.p = port_b.p;
    medium.Xi = X_start[1:Medium.nXi];
    m = V*medium.d;
    U = m*medium.u;
    if massDynamics == Dynamics.SteadyState then
      port_a.m_flow + port_b.m_flow = 0;
    else
      der(m) = port_a.m_flow + port_b.m_flow;
    end if;
  else
    // Not used without storage: fixed at the start values, apart from the ports
    medium.p = p_b_start;
    medium.h = h_b_start;
    medium.Xi = X_start[1:Medium.nXi];
    m = 0;
    U = 0;
    port_a.m_flow + port_b.m_flow = 0;
  end if;

  // Enthalpy relations (the efficiency eta_is is defined in the extending classes)
  dh_ideal = dp/Medium.density(state_a);

  // Energy balance
  Ub = port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow*
    actualStream(port_b.h_outflow) + W*nParallel;
  if V > 0 then
    if energyDynamics == Dynamics.SteadyState then
      0 = Ub;
    else
      der(U) = Ub;
    end if;
    W_lost = 0;
  else
    // The extending classes give dh, regularized near zero flow (Ub then equals W_lost) or
    // from the exact balance 0 = Ub
    W_lost = W*nParallel - abs(m_flow)*nParallel*dh;
  end if;

  // Fluid Port Boundary Conditions
  m_flow = port_a.m_flow/nParallel;
  if V > 0 then
    port_a.h_outflow = medium.h;
    port_b.h_outflow = medium.h;
    dh = medium.h - noEvent(if port_a.m_flow >= 0 then inStream(port_a.h_outflow) else inStream(port_b.h_outflow))
      "Rise over the inlet, an output only";
  else
    port_a.h_outflow = inStream(port_b.h_outflow) + dh;
    port_b.h_outflow = inStream(port_a.h_outflow) + dh;
  end if;
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);

  annotation (
    defaultComponentName="compressor",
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
<p>Base class of <code>TurboPump</code>, <code>TurboPump_homologouscurves</code>, <code>Pump_Controlled</code> and <code>Pump_Mechanical</code>: a pump, or a group of <code>nParallel</code> identical pumps, between two fluid ports, with mass and energy balances and the enthalpy rise <code>dh</code>; the extending classes add the characteristics that give the pressure rise, the shaft power <code>W</code> and the efficiency <code>eta_is</code>. Without a volume (<code>V = 0</code>, the default) the pump holds no fluid and the extending class gives <code>dh</code>; with <code>V &gt; 0</code> the fluid held in the pump (<code>medium</code>, at the <code>port_b</code> pressure, with the medium's own states) has mass and energy balances and the fluid leaves at its enthalpy <code>h_V</code>.</p>
</html>", revisions="<html>
<ul>
<li><i>20 Apr 2005</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       First release.</li>
<li><i>5 Oct 2011</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Small changes in alias variables.</li>
</ul>
</html>"));
end PartialPump_Simple;
