within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialPump "Base model for centrifugal pumps"
  import         Modelica.Units.NonSI;
  import Modelica.Constants;
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium, m_flow(
        min=if checkValve then 0 else -Modelica.Constants.inf)) "Inlet (suction) port"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium, m_flow(
        max=if checkValve then 0 else +Modelica.Constants.inf)) "Outlet (discharge) port"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  parameter Medium.AbsolutePressure p_a_start=1e5 "Pressure at port a"
    annotation (Dialog(tab="Initialization", group=
          "Start Value: Absolute Pressure"));
  parameter Medium.AbsolutePressure p_b_start=p_a_start + dp_nominal
    "Pressure at port b" annotation (Dialog(tab="Initialization", group=
          "Start Value: Absolute Pressure"));
  extends PartialPumpVolume(
    final p_start=if (exposeState_a and not exposeState_b) then p_a_start
         elseif (not exposeState_a and exposeState_b) then p_b_start else 0.5*(
        p_a_start + p_b_start),
    mb=port_a.m_flow + port_b.m_flow,
    Ub=port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow*
        actualStream(port_b.h_outflow) + Q_flow_internal + W_total
        + nParallel*dm_reg*(h_up - medium.h),
    mXib=port_a.m_flow*actualStream(port_a.Xi_outflow) + port_b.m_flow*
        actualStream(port_b.Xi_outflow) + nParallel*dm_reg*(Xi_up - medium.Xi),
    mCb=port_a.m_flow*actualStream(port_a.C_outflow) + port_b.m_flow*
        actualStream(port_b.C_outflow) + mC_flow_internal + nParallel*dm_reg*(C_up - C));
  parameter Real nParallel = 1 "# of parallel components";
  input SI.Length diameter=diameter_nominal "Impeller diameter"
    annotation (Dialog(group="Inputs"));
  // Initialization
  parameter Medium.MassFlowRate m_flow_start=0 "Mass flow rate through all pumps"
    annotation (Dialog(tab="Initialization", group=
          "Start Value: Mass Flow Rate"));
  final parameter SI.Density d_start=Medium.density_pTX(
      p_b_start,
      T_start,
      X_start) "Start density";
  final parameter SI.VolumeFlowRate V_flow_start=max(abs(m_flow_start/nParallel)/d_start,1e-5) "Start volume flow rate";
  // Advanced
  parameter Boolean exposeState_a=true
    "=true, p is calculated at port_a else m_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
  parameter Boolean exposeState_b=false
    "=true, p is calculated at port_b else m_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
  parameter Boolean checkValve=false "= true to prevent reverse flow"
    annotation (Dialog(tab="Advanced"), Evaluate=true);
  parameter SI.Acceleration g_n=Modelica.Constants.g_n
    "Gravitational acceleration" annotation (Dialog(tab="Advanced"));
  SI.PressureDifference dp=port_b.p - port_a.p "Pressure increase";
  SI.MassFlowRate m_flow(start=m_flow_start/nParallel) "Mass flow rate of one pump";
  NonSI.AngularVelocity_rpm N(start=N_nominal) "Shaft rotational speed";
  // Variables defined by closure models
  SI.Length head "Pump head (SI.Length, not SI.Height: Height has min = 0 and the head is negative past the end of the head curve and with flow forward through a slow pump)";
  SI.Power W "Shaft power of one pump";
  SI.Power W_total=nParallel*W
    "Shaft power of all nParallel pumps";
  SI.Power W_ideal "Hydraulic power of one pump";
  SItf.NonDim eta "Efficiency, negative where hydraulic and shaft power differ in sign";
  parameter SI.MassFlowRate m_flow_small(min=0)=0.01*m_flow_nominal
    "Without storage (V = 0) the balances are regularized where |m_flow| is below this value. With an efficiency, for any V, the shaft power changes sign at -m_flow_small"
    annotation (Dialog(tab="Advanced"));
  parameter SI.Power W_small(min=0)=1e-6*W_nominal
    "With use_powerCharacteristic = true, eta is reported as 0 where |W| is at most this value"
    annotation (Dialog(tab="Advanced"));
  SI.Power W_lost=nParallel*dm_reg*(medium.h - h_up)
    "Power (shaft and heat port) not given to the flowing fluid where the balances are regularized (V = 0); 0 with V > 0";
  // In forward flow the fluid leaves at port_b's pressure, so the volume flow and the head use the
  // density there, as in Modelica.Fluid.Machines (which also keeps it in reverse flow). The pump's own
  // state is at port_a's pressure with exposeState_a, and from a saturated inlet its density there
  // is a two-phase mixture's.
  SI.Density d_b=if exposeState_b then medium.d else Medium.density(Medium.setState_phX(port_b.p,
    medium.h, medium.X)) "Density at the port_b pressure and the pump's enthalpy";
  SI.VolumeFlowRate V_flow(start=V_flow_start) = m_flow/d_b
    "Volume flow rate of one pump";
  replaceable model FlowChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PerformanceCurve
    constrainedby TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.PartialFlowChar
    "Head vs. Volumetric flow rate" annotation (Dialog(group=
          "Characteristics: Based on single pump nominal conditions"),
      choicesAllMatching=true);
  FlowChar flowChar(
    redeclare final package Medium = Medium,
    final state=medium.state,
    final V_flow_start=V_flow_start,
    final V_flow=V_flow,
    final V_flow_nominal=V_flow_nominal,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal,
    final head_nominal=head_nominal,
    final checkValve=checkValve) "Head characteristic"
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));
  parameter Boolean use_powerCharacteristic=false
    "= true to use PowerChar, false to use EfficiencyChar" annotation (Evaluate=
        true, Dialog(group=
          "Characteristics: Based on single pump nominal conditions"));
  replaceable model PowerChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.Constant
    constrainedby TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PartialPowerChar
    "Power consumption vs. Volumetric flow rate" annotation (Dialog(group=
          "Characteristics: Based on single pump nominal conditions", enable=
          use_powerCharacteristic), choicesAllMatching=true);
  PowerChar powerChar(
    redeclare final package Medium = Medium,
    final state=medium.state,
    final V_flow_start=V_flow_start,
    final V_flow=V_flow,
    final V_flow_nominal=V_flow_nominal,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal,
    final W_nominal=W_nominal,
    final d_nominal=d_nominal,
    final m_flow=m_flow) "Power characteristic"
    annotation (Placement(transformation(extent={{-56,84},{-44,96}})));
  replaceable model EfficiencyChar =
      TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant
    constrainedby TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.PartialEfficiencyChar
    "Efficiency vs. Volumetric flow rate" annotation (Dialog(group=
          "Characteristics: Based on single pump nominal conditions", enable=
          not use_powerCharacteristic), choicesAllMatching=true);
  EfficiencyChar efficiencyChar(
    redeclare final package Medium = Medium,
    final state=medium.state,
    final V_flow_start=V_flow_start,
    final V_flow=V_flow,
    final V_flow_nominal=V_flow_nominal,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal) "Efficiency characteristic"
    annotation (Placement(transformation(extent={{-76,84},{-64,96}})));
  // Nominal conditions: Single pump basis
  parameter NonSI.AngularVelocity_rpm N_nominal=1500 "Pump speed"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Length diameter_nominal=0.1 "Impeller diameter"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter TRANSFORM.Fluid.Types.ImpellerScaling impellerScaling=
    TRANSFORM.Fluid.Types.ImpellerScaling.Similar
    "Affinity law for a diameter other than diameter_nominal: a similar pump or a trimmed impeller"
    annotation (Evaluate=true, Dialog(group=
          "Characteristics: Based on single pump nominal conditions"));
  parameter SI.PressureDifference dp_nominal=1e5 "Pressure increase"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.MassFlowRate m_flow_nominal=1 "Mass flow rate"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Density d_nominal=Medium.density_phX(
      p_b_start,
      h_start,
      X_start) "Density at the nominal point; by default that of the start values, so set it"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  final parameter SI.VolumeFlowRate V_flow_nominal=m_flow_nominal/d_nominal "Nominal volume flow rate";
  final parameter SI.Power W_nominal=dp_nominal*V_flow_nominal "Nominal hydraulic power";
  final parameter SI.Height head_nominal=dp_nominal/(d_nominal*Modelica.Constants.g_n) "Nominal head";
  parameter Boolean use_HeatPort = false "= true to add a heat port (heatPort)" annotation(Dialog(tab="Advanced"),Evaluate=true);
  parameter Boolean use_TraceMassPort = false "= true to add a trace-substance port (traceMassPort)" annotation(Dialog(tab="Advanced"),Evaluate=true);
  parameter Real MMs[Medium.nC]=fill(1, Medium.nC)
    "Molar mass [kg/mol], or atoms per mole if C counts atoms"
    annotation (Dialog(group="Closure Models", enable=use_TraceMassPort));
  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=medium.T, Q_flow=
        Q_flow_internal)                                                                      if use_HeatPort "Heat into the fluid in the pump"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}}),
        iconTransformation(extent={{-10,-70},{10,-50}})));
  HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(
    nC=Medium.nC,
    C=C .* medium.d ./ MMs,
    n_flow=mC_flow_internal ./ MMs)                                                                                            if use_TraceMassPort "Trace substances into the fluid in the pump"
    annotation (Placement(transformation(extent={{30,-50},{50,-30}}),
        iconTransformation(extent={{30,-50},{50,-30}})));
protected
  parameter Boolean torqueFromEfficiency=false
    "= true where the shaft torque comes from an efficiency; the shaft-driven classes set it";
  NonSI.AngularVelocity_rpm N_shaft=N
    "Speed of the shaft; Pump_wShaft limits N to positive values";
  SI.Power W_curve "Shaft power from the characteristics";
  // A pump at rest has no shaft power, whatever its characteristics give, and the fluid takes no more than the
  // shaft gives. Below 5 % of N_nominal the power falls with the square of the speed; see the shaft torque in
  // Pump_wShaft
  Real r_W=noEvent(if abs(N_shaft) >= 0.05*N_nominal then 1 else (N_shaft/(0.05*N_nominal))^2)
    "Part of W_curve that the pump takes, 1 in normal running";
  SI.HeatFlowRate Q_flow_internal;
  SItf.ExtraPropertyFlowRate mC_flow_internal[Medium.nC];
  // Without storage (V = 0) the balances are algebraic and at zero flow do not fix the pump's
  // h, Xi and C. The terms with dm_reg in Ub, mXib and mCb replace |m_flow| by m_flow_reg
  // (>= m_flow_small/2) and the inflow by the upstream value, so h stays finite (at zero flow
  // h = h_up + (W_total + Q_flow_internal)/(nParallel*m_flow_reg)); where |m_flow| >= m_flow_small,
  // dm_reg = 0.
  // smoothMax_quadratic and regStep, not an inline noEvent(if ...): OpenModelica's index
  // reduction differentiates these balances, and with an inline upstream pick
  // noEvent(if m_flow >= 0 then inStream(port_a...) else inStream(port_b...)) it could not
  // translate TRANSFORMTest's Pump_DiameterAffinity and Pump_ImpellerTrim.
  // With m_flow_small = 0 nothing is regularized (dm_reg = 0), and smoothMax_quadratic, which
  // divides by its band, is not used.
  SI.MassFlowRate m_flow_reg=if m_flow_small > 0 then TRANSFORM.Math.smoothMax_quadratic(m_flow,
    -m_flow, 2*m_flow_small) else abs(m_flow)
    "|m_flow|, with a C1 quadratic >= m_flow_small/2 below m_flow_small";
  SI.MassFlowRate dm_reg=if V > 0 then 0 else m_flow_reg - abs(m_flow)
    "Regularization flow (V = 0, |m_flow| < m_flow_small)";
  Medium.SpecificEnthalpy h_up=Modelica.Fluid.Utilities.regStep(m_flow, inStream(port_a.h_outflow),
    inStream(port_b.h_outflow), m_flow_small) "Upstream specific enthalpy";
  Medium.MassFraction Xi_up[Medium.nXi]=Modelica.Fluid.Utilities.regStep(m_flow, inStream(
    port_a.Xi_outflow), inStream(port_b.Xi_outflow), m_flow_small) "Upstream mass fractions";
  SItf.ExtraProperty C_up[Medium.nC]=Modelica.Fluid.Utilities.regStep(m_flow, inStream(
    port_a.C_outflow), inStream(port_b.C_outflow), m_flow_small) "Upstream trace substances";
equation
  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;
  if not use_TraceMassPort then
    mC_flow_internal = zeros(Medium.nC);
  end if;
  // Warnings, without events: normal running does not notice them. 5 % is the relative speed below which
  // the curves no longer follow the affinity laws (delta of Math.PerformanceCurve)
  assert(noEvent(N >= 0.05*N_nominal and m_flow >= -m_flow_small and (not torqueFromEfficiency
    or m_flow > m_flow_small)),
    "The pump is outside normal running (N = " + String(N) + " rpm, m_flow = " + String(m_flow)
      + " kg/s): its speed is below 5 % of N_nominal (at rest, almost at rest or turning backwards), "
      + "its flow is reversed, or it is driven by a shaft, takes its power from an efficiency and has "
      + "no flow. Its head, flow, power and torque are then not those of a real pump. Use "
      + "Fluid.Machines.Pump_FourQuadrant, which covers these cases.",
    AssertionLevel.warning);
  W_ideal = m_flow/d_b*dp;
  if use_powerCharacteristic then
    W_curve = powerChar.W;
    // 1 %: a curve that is exact at the nominal point follows the density. A power of 0 W, the
    // default of Power.Constant, is a pump whose power is not asked for.
    assert(noEvent(not (N >= 0.05*N_nominal and m_flow > m_flow_small and dp > 0 and abs(W) >
      W_small and W_ideal > 1.01*W)),
      "The power characteristic gives a shaft power W = " + String(W) + " W below the hydraulic power "
        + "of " + String(W_ideal) + " W, an efficiency above 1. Check the power curve against the head "
        + "curve, and d_nominal. For a fluid denser than d_nominal set useDensityScaling = true in "
        + "Power.PerformanceCurve.",
      AssertionLevel.warning);
    eta = noEvent(if abs(W) > W_small then W_ideal/W else 0);
  else
    eta = efficiencyChar.eta;
    assert(eta > 0, "The efficiency characteristic gives no positive efficiency at this flow (eta = "
      + String(eta) + ", for example at zero or reverse flow), and the shaft power follows from it. "
      + "Use a power characteristic (use_powerCharacteristic = true) or an efficiency curve with "
      + "positive values at these flows, or the pump Fluid.Machines.Pump_FourQuadrant.");
    // Positive in forward and in reverse flow, but the sign changes at -m_flow_small, not at zero flow: a pump
    // on a shaft stays at zero flow after a trip only if a small reverse flow speeds the shaft up. With
    // abs(m_flow) it would slow the shaft down, and rounding errors would end in full reverse flow
    W_curve = W_ideal/eta*Modelica.Fluid.Utilities.regStep(m_flow + m_flow_small, 1, -1, m_flow_small);
  end if;
  W = r_W*W_curve;
  head = flowChar.head;
  dp = d_b*g_n*head;
  if exposeState_a and exposeState_b then
    assert(false,
      "Single volume components cannot expose state at both ports a and b");
    //     port_a.p = medium.p;
    //     port_b.p = medium.p;
  elseif exposeState_a and not exposeState_b then
    port_a.p = medium.p;
    port_b.m_flow/nParallel = -m_flow;
  elseif not exposeState_a and exposeState_b then
    port_a.m_flow/nParallel = m_flow;
    port_b.p = medium.p;
  else
    port_a.m_flow/nParallel = m_flow;
    port_b.m_flow/nParallel = -m_flow;
  end if;
  // Boundary Conditions
  port_a.h_outflow = medium.h;
  port_b.h_outflow = medium.h;
  //port_b.p = medium.p;
  port_a.Xi_outflow = medium.Xi;
  port_b.Xi_outflow = medium.Xi;
  port_a.C_outflow = C;
  port_b.C_outflow = C;
  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},
            {100,100}}), graphics={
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
          fillColor={255,255,255}),
        Ellipse(
          extent={{-92,30},{-108,-30}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a),
        Ellipse(
          extent={{108,28},{92,-32}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b)}),   Documentation(info="<html>
<p>Base of <code>Pump</code> and <code>Pump_wShaft</code>: a centrifugal pump that holds one fluid state. Each characteristic describes one pump at <code>N_nominal</code> and <code>diameter_nominal</code>, and is scaled to other speeds and impeller diameters by the affinity laws.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The pump is for normal running; the range, and the pump for all other cases, are on the page of <a href=\"modelica://TRANSFORM.Fluid.Machines\">Fluid.Machines</a>.</li>
<li><code>impellerScaling = Similar</code> is a geometrically similar pump (flow ~ D<sup>3</sup>, head ~ D<sup>2</sup>, power ~ D<sup>5</sup>); <code>Trimmed</code> is the same pump with its impeller cut down (flow ~ D, head ~ D<sup>2</sup>, power ~ D<sup>3</sup>, same efficiency). The trimming law is an approximation for small cuts; a manufacturer's curve for the trimmed diameter is more accurate.</li>
<li>Without a volume (<code>V = 0</code>) the outlet temperature is not physical below <code>m_flow_small</code>, where <code>W_lost</code> shows the power the flow does not carry. Set <code>V</code> to the pump's fluid volume when the flow can stop and that matters. With <code>m_flow_small = 0</code> the pump needs a volume to pass zero flow.</li>
</ul>
<h4>Use</h4>
<ul>
<li>With <code>use_powerCharacteristic = true</code>, choose a <code>PowerChar</code> too: the default draws no power.</li>
<li>Set <code>d_nominal</code>, the density at the nominal point. By default it is that of the start values, so a new start value would change the nominal volume flow rate and head, and with them the pump.</li>
</ul>
<h4>References</h4>
<p>Adapted from <code>Modelica.Fluid.Machines.BaseClasses.PartialPump</code> in the Modelica Standard Library.</p>
</html>"));
end PartialPump;
