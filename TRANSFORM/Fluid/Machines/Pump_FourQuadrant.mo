within TRANSFORM.Fluid.Machines;
model Pump_FourQuadrant
  "Pump with a four-quadrant (Suter-form) map: head and shaft torque at any flow and speed"
  // The body (ports, mass and energy balance, optional volume V, optional ports, nParallel, start
  // values) is PartialPump_Simple, for any medium; it takes m_flow_small as its regularization
  // band. NPSHa is in the optional Monitoring part (FourQuadrant.Monitoring.NPSH), which alone
  // needs a two-phase medium.
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialPump_Simple(
    m_flow_start=nParallel*m_flow_nominal,
    p_b_start=p_a_start + dp_nominal,
    final m_flow_band=m_flow_small);
  import Modelica.Constants.pi;
  import NonSI = Modelica.Units.NonSI;
  import Functions =
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant.Functions;

  // ---------------------------------------------------------------- rated point
  parameter SI.MassFlowRate m_flow_nominal "Rated mass flow rate (single pump)"
    annotation (Dialog(group="Rated point (single pump)"));
  parameter SI.PressureDifference dp_nominal "Rated pressure rise"
    annotation (Dialog(group="Rated point (single pump)"));
  parameter SI.AngularVelocity omega_nominal(displayUnit="rpm") "Rated speed"
    annotation (Dialog(group="Rated point (single pump)"));
  parameter SI.Density d_nominal=Medium.density_phX(p_b_start, h_a_start, X_start)
    "Density at the rated point (as d: inlet enthalpy at the discharge pressure)"
    annotation (Dialog(group="Rated point (single pump)"));
  parameter SI.Efficiency eta_nominal=if use_curve then (if use_powerCurve then
      dp_nominal*V_flow_nominal/max(W_curve_nominal, Modelica.Constants.eps) else
      TRANSFORM.Math.cspline(1, v_pts, eta_curve, deta_pts)) else 0.8
    "Efficiency at the rated point (map torque; friction is added on top, except with curveIncludesFriction); from the user curve if given"
    annotation (Dialog(group="Rated point (single pump)"));

  parameter SI.Length diameter_nominal=0.1524
    "Impeller diameter at the rated point (only the ratio diameter/diameter_nominal is used)"
    annotation (Dialog(group="Rated point (single pump)"));
  parameter TRANSFORM.Fluid.Types.ImpellerScaling impellerScaling=
    TRANSFORM.Fluid.Types.ImpellerScaling.Similar
    "Affinity law where diameter differs from diameter_nominal"
    annotation (Evaluate=true, Dialog(group="Rated point (single pump)"));
  input SI.Length diameter=diameter_nominal "Impeller diameter"
    annotation (Dialog(group="Inputs"));
  final parameter Real n_D=if impellerScaling == TRANSFORM.Fluid.Types.ImpellerScaling.Similar
       then 3 else 1 "Exponent of the diameter ratio for the flow (head: 2, torque: n_D + 2)";

  final parameter SI.VolumeFlowRate V_flow_nominal=m_flow_nominal/d_nominal;
  final parameter SI.Height head_nominal=dp_nominal/(d_nominal*Modelica.Constants.g_n);
  final parameter SI.Torque tau_nominal=dp_nominal*V_flow_nominal/(max(eta_nominal,
    Modelica.Constants.eps)*omega_nominal)
    "Map (hydraulic) torque at the rated point (divisor at least eps; see eta_div)";
  final parameter Real f_nominal=if use_shaft then (c0 + c1 + c2)/sqrt(1 + alpha_small^2) else 0
    "Friction torque at rated speed, fraction of tau_nominal";
  final parameter SI.Torque tau_shaft_nominal=tau_nominal + (if use_shaft and not
      frictionFromCurve then tau_nominal*(c0 + c1 + c2)/sqrt(1 + alpha_small^2) else 0)
    "Shaft torque at the rated point: map torque plus friction (with frictionFromCurve: tau_nominal, the curve's own)";
  final parameter Real f_curve=if frictionFromCurve then f_nominal else 0
    "Friction at rated speed taken out of the user curve, fraction of tau_nominal (0 unless curveIncludesFriction)";
  final parameter Real Ns_US=Functions.specificSpeedUS(omega_nominal, V_flow_nominal,
      head_nominal) "Specific speed, US units (rpm, gpm, ft)";
  final parameter Integer suggestedSet=if Ns_US < sqrt(1800*7600) then 1 elseif Ns_US < sqrt(
      7600*13500) then 2 else 3
    "Nearest of Wylie & Streeter's sets by specific speed (1 Radial 1800, 2 Mixed 7600, 3 Axial 13500); a suggestion only, NonDimCurve is not changed";

  // ---------------------------------------------------------------- map data
  replaceable model NonDimCurve =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Radial
    constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.PartialNonDimCurve
    "Reference set (whole map, or outside the user's arc)"
    annotation (choicesAllMatching=true, Dialog(group="Map data"));
  NonDimCurve nonDimCurve;

  parameter Boolean use_curve=false
    "= true: the user's rated-speed curve on the normal-pumping arc, joined to the reference set"
    annotation (Evaluate=true, Dialog(group="Map data"));
  parameter SI.VolumeFlowRate V_flow_curve[:]={0,1,1.5}*V_flow_nominal
    "User curve: volume flow rates at rated speed, strictly increasing; points below 0 (reverse flow) need shaft-power data (use_powerCurve)"
    annotation (Dialog(group="Map data", enable=use_curve));
  parameter SI.Height head_curve[size(V_flow_curve, 1)]={2,1,0}*head_nominal
    "User curve: head at V_flow_curve"
    annotation (Dialog(group="Map data", enable=use_curve));
  parameter Boolean use_powerCurve=false
    "= true: shaft power W_curve given; false: efficiency eta_curve"
    annotation (Evaluate=true, Dialog(group="Map data", enable=use_curve));
  parameter SI.Efficiency eta_curve[size(V_flow_curve, 1)]=fill(0.8, size(V_flow_curve, 1))
    "User curve: efficiency at V_flow_curve, flows >= 0 only (from zero flow, the first point shapes the efficiency between the low-flow band and the second point)"
    annotation (Dialog(group="Map data", enable=use_curve and not use_powerCurve));
  parameter SI.Power W_curve[size(V_flow_curve, 1)]=fill(0, size(V_flow_curve, 1))
    "User curve: shaft power at V_flow_curve"
    annotation (Dialog(group="Map data", enable=use_curve and use_powerCurve));
  parameter SI.Angle theta_band_a=theta_0 - pi/2
    "Band below the user arc over which its offset from the reference set fades to 0 (default: to zero speed, theta = pi/2)"
    annotation (Dialog(group="Map data", enable=use_curve));
  parameter SI.Angle theta_band_b=3*pi/2 - theta_1
    "Band above the user arc over which its offset from the reference set fades to 0 (default: to zero speed, theta = 3*pi/2)"
    annotation (Dialog(group="Map data", enable=use_curve));

  final parameter Integer n=size(V_flow_curve, 1);
  final parameter Real v_pts[n]=V_flow_curve/V_flow_nominal;
  final parameter Real h_pts[n]=head_curve/head_nominal;
  final parameter Real beta_ref_pi=Modelica.Math.Vectors.interpolate(nonDimCurve.table_beta[:,
      1], nonDimCurve.table_beta[:, 2], pi)/nonDimCurve.tCCF
    "Reference torque at shut-off (alpha = 1, v = 0)";
  // The efficiency and power data divide at parameter time, and the tools evaluate such a division
  // before the asserts below run (eta_curve > 0, eta_nominal > 0, W_curve_nominal > 0): every such
  // divisor is at least eps (eta_div, eta_b, eta_nominal in tau_nominal, W_curve_nominal in
  // eta_nominal), so the assert's message is what the user sees. No value a pump has is changed by it.
  final parameter Real eta_div[n]={max(eta_curve[i], Modelica.Constants.eps) for i in 1:n}
    "eta_curve, at least eps (divisor only)";
  final parameter Real beta_pts[n]={(if use_powerCurve then W_curve[i]/(tau_nominal*
      omega_nominal) elseif v_pts[i] > 0 then dp_nominal*h_pts[i]*V_flow_nominal*v_pts[i]/(
      eta_div[i]*tau_nominal*omega_nominal) else beta_ref_pi) - f_curve for i in 1:n}
    "Relative map torque at the user points (less f_curve); at zero flow from efficiency data: the reference set's";
  final parameter Real dh_pts[n]=TRANSFORM.Math.splineDerivatives(
      x=v_pts,
      y=h_pts,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=h_pts, strict=false));
  final parameter Real dbeta_pts[n]=TRANSFORM.Math.splineDerivatives(
      x=v_pts,
      y=beta_pts,
      ensureMonotonicity=TRANSFORM.Math.isMonotonic(x=beta_pts, strict=false))
    "Torque spline slopes (shaft-power data: the power is splined directly)";
  // Efficiency data: on the arc the torque is eta_nominal*h(v)*v/eta(v), so the shaft power is the
  // hydraulic power over the user's efficiency, interpolated in efficiency (C1, shape-preserving:
  // between two points it stays between their values). For a curve from zero flow the efficiency
  // says nothing about the torque at zero flow (0/0, or 0 when eta(0) > 0), so there the torque is
  // the reference set's shut-off torque, run to the efficiency torque over 0 < v < v_eta_small with
  // a cubic matching value and slope at both ends (no division there). The band reaches the second
  // point or 0.5 x rated flow, whichever is lower. Rejected: a 5 % band, which notched the torque
  // for constant efficiency; and the efficiency data down to zero flow, which made the torque
  // negative in reverse flow and made the pump depend on the first point's efficiency.
  final parameter Real deta_pts[n]=Functions.shapeSlopes(v_pts, eta_curve)
    "Efficiency spline slopes";
  // The band exists only for efficiency data starting exactly at v = 0. A curve with reverse points
  // needs shaft-power data (assert below); with 0 inside the arc the torque there is the user's power
  // spline. (v_pts[1] >= 0 here keeps an efficiency curve with reverse points out of the band's own
  // assert, so that the shaft-power assert is the one that stops it.)
  final parameter Boolean shutOffBand=not use_powerCurve and v_pts[1] <= 0 and v_pts[1] >= 0
    "= true: efficiency data from zero flow, torque joined from the shut-off torque below v_eta_small";
  final parameter Real v_b=if shutOffBand then v_eta_small else v_pts[1]
    "Relative flow from which the torque follows the efficiency data";
  final parameter Real eta_b=max(TRANSFORM.Math.cspline(v_b, v_pts, eta_curve, deta_pts),
      Modelica.Constants.eps) "Efficiency at v_b, at least eps (divisor only; see eta_div)";
  final parameter Real h_b=TRANSFORM.Math.cspline(v_b, v_pts, h_pts, dh_pts);
  final parameter Real beta_b=eta_nominal*h_b*v_b/eta_b "Efficiency-data torque at v_b";
  final parameter Real dbeta_b=eta_nominal*((Functions.splineSlope(v_b, v_pts, h_pts, dh_pts)*
      v_b + h_b)/eta_b - h_b*v_b*Functions.splineSlope(v_b, v_pts, eta_curve, deta_pts)/eta_b^2)
    "Its slope d(beta)/dv";
  parameter Real v_eta_small=min(v_pts[2], 0.5)
    "Efficiency data from zero flow: below this relative flow the torque runs from the reference set's shut-off torque to the efficiency data's"
    annotation (Dialog(tab="Advanced", enable=use_curve and not use_powerCurve));
  // Join of value and slope: the user's WH and WB and their slopes d/dtheta at the arc ends; on the arc
  // WH = h(v)*cos(phi)^2, v = tan(phi), phi = theta - pi, so dWH/dtheta = h'(v) - h(v)*sin(2*phi).
  // The arc runs from the first point to the last at rated speed, theta_0 = pi + atan(v_1) to
  // theta_1 = pi + atan(v_n); with reverse points theta_0 < pi and the join below it fades out by
  // theta = pi/2 (zero speed, reverse flow), as without them
  final parameter Real beta_n=if use_powerCurve then beta_pts[n] else eta_nominal*h_pts[n]*v_pts[n]/
      eta_div[n] - f_curve "User map torque at the arc end";
  final parameter Real dbeta_n=if use_powerCurve then dbeta_pts[n] else eta_nominal*((dh_pts[n]*
      v_pts[n] + h_pts[n])/eta_div[n] - h_pts[n]*v_pts[n]*deta_pts[n]/eta_div[n]^2)
    "Its slope d(beta)/dv";
  final parameter Real dWHu0=dh_pts[1] - h_pts[1]*2*v_pts[1]/(1 + v_pts[1]^2);
  final parameter Real dWHu1=dh_pts[n] - h_pts[n]*2*v_pts[n]/(1 + v_pts[n]^2);
  final parameter Real dWBu1=dbeta_n - beta_n*2*v_pts[n]/(1 + v_pts[n]^2);
  final parameter SI.Angle theta_0=pi + atan(v_pts[1])
    "Start of the user arc (below pi with reverse points)";
  final parameter SI.Angle theta_1=pi + atan(v_pts[n]) "End of the user arc";

  // ---------------------------------------------------------------- drive
  parameter Boolean use_shaft=true
    "= true: rotational flange (speed follows the shaft); false: speed, flow or pressure-rise set point"
    annotation (Evaluate=true, Dialog(group="Drive"));
  parameter SI.MomentOfInertia J=0
    "Impeller and shaft inertia inside the pump (the motor's goes outside)"
    annotation (Evaluate=true, Dialog(group="Drive", enable=use_shaft));
  // Friction is off by default: a manufacturer's shaft-power or efficiency curve, and eta_nominal,
  // are total pump data measured at the coupling, so the bearing and seal losses at rated speed are
  // already in them; a default friction counts them twice. The low-speed drag that sets a coast-down
  // is not published data. Set c0, c1, c2 only from low-speed data (a coast-down test); with a user
  // curve, curveIncludesFriction then keeps the rated-speed shaft power as given. Rejected: a
  // default c0 of 0.005, 0.01 or 0.02.
  parameter Real c0=0 "Friction torque, constant part, fraction of tau_nominal (set from low-speed data)"
    annotation (Dialog(group="Drive: shaft friction", enable=use_shaft));
  parameter Real c1=0 "Friction torque, part times |alpha|, fraction of tau_nominal"
    annotation (Dialog(group="Drive: shaft friction", enable=use_shaft));
  parameter Real c2=0 "Friction torque, part times alpha^2, fraction of tau_nominal"
    annotation (Dialog(group="Drive: shaft friction", enable=use_shaft));
  parameter Real alpha_small=0.01
    "Below this relative speed the friction sign is smoothed (friction ~ alpha/alpha_small)"
    annotation (Dialog(group="Drive: shaft friction", enable=use_shaft));
  // A measured shaft-power or efficiency curve already contains the bearing and seal losses (both
  // kinds of curve, not only power curves). With curveIncludesFriction the friction
  // at rated speed, f_curve, is taken out of the curve's torque at parameter time: a constant shift
  // of the whole arc's map torque (the shut-off band from the reference torque included), so d(beta)/dv
  // is unchanged and the join slopes use the shifted end values. The shaft power at rated speed is then
  // the user's curve, friction included, and the friction is not counted twice.
  parameter Boolean curveIncludesFriction=false
    "= true: the user curve (W_curve or eta_curve) already contains the shaft friction; the friction at rated speed is taken out of it"
    annotation (Evaluate=true, Dialog(group="Drive: shaft friction", enable=use_shaft and use_curve));
  final parameter Boolean frictionFromCurve=use_shaft and use_curve and curveIncludesFriction
    "= true: the friction at rated speed is taken out of the user curve";
  parameter String controlType="RPM" "Set point without shaft"
    annotation (Dialog(group="Drive", enable=not use_shaft), choices(
      choice="RPM",
      choice="m_flow",
      choice="pressure_a",
      choice="pressure_b",
      choice="dp"));
  parameter Boolean use_port=false "= true: set point from inputSignal"
    annotation (Evaluate=true, Dialog(group="Drive", enable=not use_shaft));
  parameter Real k_inputSignal=1.0 "Set point = k_inputSignal*inputSignal"
    annotation (Dialog(group="Drive", enable=not use_shaft and use_port));
  // The set points are inputs, as in Pump and Pump_Controlled: a modifier may bind them to a
  // time-varying expression without the port.
  input NonSI.AngularVelocity_rpm N_input=Modelica.Units.Conversions.to_rpm(
      omega_nominal) "Speed set point (RPM, no port)"
    annotation (Dialog(group="Drive", enable=not use_shaft and not use_port));
  input SI.MassFlowRate m_flow_input=m_flow_nominal
    "Flow set point per pump (m_flow, no port)"
    annotation (Dialog(group="Drive", enable=not use_shaft and not use_port));
  input SI.Pressure p_input=if controlType == "pressure_a" then p_a_start else p_b_start
    "Absolute pressure set point at port_a (pressure_a) or port_b (pressure_b), no port"
    annotation (Dialog(group="Drive", enable=not use_shaft and not use_port));
  input SI.PressureDifference dp_input=dp_nominal "Pressure-rise set point (dp, no port)"
    annotation (Dialog(group="Drive", enable=not use_shaft and not use_port));

  parameter SI.MassFlowRate m_flow_small(min=0)=0.01*m_flow_nominal
    "Without storage (V = 0) the enthalpy rise and the heat and trace substances of the optional ports are regularized where |m_flow| is below this value"
    annotation (Dialog(tab="Advanced"));
  parameter Boolean checkValve=false
    "= true: no reverse flow; a pump that cannot reach the outlet pressure holds zero flow"
    annotation (Evaluate=true, Dialog(group="Drive"));

  // ---------------------------------------------------------------- degradation and monitoring
  replaceable model Degradation =
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant.Degradation.Identity
    constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant.Degradation.PartialSlot
    "Head and torque degradation (NPSH, two-phase); default none"
    annotation (choicesAllMatching=true, Dialog(group="Degradation"));
  Degradation degradation(
    redeclare final package Medium = Medium,
    state_in=state_a,
    v=v,
    alpha=alpha,
    h1=h1,
    beta1=beta1);
  replaceable model Monitoring =
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant.Monitoring.Base
    constrainedby
    TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant.Monitoring.Base
    "Optional monitoring; Monitoring.NPSH gives monitoring.NPSHa (two-phase media only)"
    annotation (choicesAllMatching=true, Dialog(group="Degradation"));
  Monitoring monitoring(redeclare final package Medium = Medium, final state_in=state_a);

  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft(phi=phi, tau=tau) if use_shaft
    annotation (Placement(transformation(extent={{-10,50},{10,70}}),
        iconTransformation(extent={{-10,50},{10,70}})));
  Modelica.Blocks.Interfaces.RealInput inputSignal if use_port and not use_shaft
    "Set point: speed in rpm (RPM), flow per pump in kg/s (m_flow), absolute pressure in Pa (pressure_a, pressure_b), pressure rise in Pa (dp)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=-90,
        origin={0,80}), iconTransformation(extent={{-10,-10},{10,10}}, rotation=-90,
        origin={0,70})));

  // ---------------------------------------------------------------- variables
  SI.AngularVelocity omega(start=omega_nominal) "Shaft speed";
  NonSI.AngularVelocity_rpm N=Modelica.Units.Conversions.to_rpm(omega) "Shaft speed in rpm, as Pump's N";
  SI.Power W_total=nParallel*W "Shaft power of all nParallel pumps";
  SI.Angle phi(start=0) "Shaft angle (0 without shaft)";
  SI.Torque tau "Torque at the shaft: J*der(omega) + tau_hyd + tau_f";
  SI.Torque tau_hyd "Map (hydraulic) torque";
  SI.Torque tau_f "Friction torque (0 without shaft)";
  Real alpha(start=1) "Relative speed omega/omega_nominal";
  Real v(start=m_flow_start/nParallel/d_nominal/V_flow_nominal) "Relative flow V_flow/V_flow_nominal";
  Real s_cv(start=max(0, m_flow_start/nParallel/d_nominal/V_flow_nominal))
    "With checkValve: open (> 0), the relative flow v; closed (<= 0), minus the head the valve holds over head_nominal*(diameter/diameter_nominal)^2; 0 without checkValve";
  Real gamma "Density ratio d/d_nominal";
  SI.Angle theta "Suter angle pi + atan2(v, alpha)";
  SI.Angle theta_c "theta clamped to the user arc";
  Real s_join "Distance beyond the user arc, as a fraction of its band (0 on the arc)";
  Real w_join "Weight of the user curve's offset: 1 on the arc, fading smoothly to 0 across the band";
  Real alpha2v2 "alpha^2 + v^2";
  Real WH "Suter head h/(alpha^2 + v^2)";
  Real WB "Suter torque beta/(gamma*(alpha^2 + v^2))";
  Real h1 "Single-phase relative head";
  Real beta1 "Single-phase relative torque";
  Real h "Relative head (after the degradation slot)";
  Real beta "Relative torque (after the degradation slot)";
  Real dWB_pi
    "Reference set's torque slope dWB/dtheta at shut-off (= d(beta)/dv at alpha = 1, v = 0): the user arc's torque starts with it";
  SI.Length head
    "Head (SI.Length, not SI.Height: Height has min = 0 and the head is negative where the pump acts as a resistance or a turbine)";
  SI.Temperature T_a=Medium.temperature(state_a);
  SI.Pressure p_a=port_a.p;
  // Density at the discharge pressure (as Modelica.Fluid's PartialPump, whose density is its own
  // fluid's at port_b's pressure). The inlet pressure is not in it, so the pump closes no loop
  // through port_a.p (p_a -> density -> v -> head -> dp -> p_a): with the inlet density
  // OpenModelica's numerical Jacobian lost that loop's column at zero flow, and a stopped pump cost
  // many times the steps. Enthalpy and composition stay the inlet's
  // (inStream(port_a)), with and without storage V, so only the pressure differs from the inlet state;
  // the held fluid's enthalpy (MSL) would add the pump's own heating. For a liquid this changes the
  // density by the compressibility times the pump's rise; for a gas by the
  // pressure ratio, which is why the class is for liquids. Rejected: the density at a fixed start
  // pressure (error unbounded for any medium).
  SI.Density d=Medium.density(Medium.setState_phX(port_b.p, inStream(port_a.h_outflow),
    inStream(port_a.Xi_outflow)))
    "Density for flow, head and torque: inlet enthalpy and composition at the discharge pressure";
  SI.VolumeFlowRate V_flow "Volume flow rate at density d, single pump";

  Modelica.Blocks.Tables.CombiTable1Dv WH_ref(
    table=nonDimCurve.table_h,
    columns={2,2},
    smoothness=Modelica.Blocks.Types.Smoothness.MonotoneContinuousDerivative1,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic)
    "Reference head at theta and theta_c";
  Modelica.Blocks.Tables.CombiTable1Dv WB_ref(
    table=nonDimCurve.table_beta,
    columns={2,2,2,2},
    smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
    extrapolation=Modelica.Blocks.Types.Extrapolation.Periodic)
    "Reference torque at theta, theta_c and either side of shut-off (its slope there)";

protected
  // The table inputs come through connections (as in TurboPump): bound as modifiers, Dymola's check of
  // this class on its own (medium not yet chosen) reported it singular, and set by equations, its
  // pedantic check rejected the unconnected inputs
  Modelica.Blocks.Sources.RealExpression u_WH[2](y={theta,theta_c}) "Inputs of WH_ref";
  Modelica.Blocks.Sources.RealExpression u_WB[4](y={theta,theta_c,pi - dtheta_fd,pi + dtheta_fd})
    "Inputs of WB_ref";
  Modelica.Blocks.Interfaces.RealInput inputSignal_int;
  constant SI.Angle dtheta_fd=1e-4 "Step of the central difference for dWB_pi and the join slopes";
  // Join of value and slope: the reference set's slopes at the arc ends, at parameter time from
  // table objects of their own (same data, smoothness and extrapolation as WH_ref and WB_ref), so
  // that the map equations without a user curve are the same as with no slope match (run-time
  // lookups there changed OpenModelica's results for pumps without a user curve)
  parameter Modelica.Blocks.Types.ExternalCombiTable1D tableID_h=
    Modelica.Blocks.Types.ExternalCombiTable1D("NoName", "NoName", nonDimCurve.table_h, {2},
    Modelica.Blocks.Types.Smoothness.MonotoneContinuousDerivative1,
    Modelica.Blocks.Types.Extrapolation.Periodic, false) "Reference head table (join slopes)";
  parameter Modelica.Blocks.Types.ExternalCombiTable1D tableID_b=
    Modelica.Blocks.Types.ExternalCombiTable1D("NoName", "NoName", nonDimCurve.table_beta, {2},
    Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
    Modelica.Blocks.Types.Extrapolation.Periodic, false) "Reference torque table (join slopes)";
  final parameter Real dWHr0=(Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_h, 1,
    theta_0 + dtheta_fd) - Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_h, 1,
    theta_0 - dtheta_fd))/(2*dtheta_fd)/nonDimCurve.hCCF "Reference dWH/dtheta at the arc start";
  final parameter Real dWHr1=(Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_h, 1,
    theta_1 + dtheta_fd) - Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_h, 1,
    theta_1 - dtheta_fd))/(2*dtheta_fd)/nonDimCurve.hCCF "Reference dWH/dtheta at the arc end";
  final parameter Real dWBr0=(Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    theta_0 + dtheta_fd) - Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    theta_0 - dtheta_fd))/(2*dtheta_fd)/nonDimCurve.tCCF "Reference dWB/dtheta at the arc start";
  final parameter Real dWBr1=(Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    theta_1 + dtheta_fd) - Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    theta_1 - dtheta_fd))/(2*dtheta_fd)/nonDimCurve.tCCF "Reference dWB/dtheta at the arc end";
  final parameter Real dWBr_pi=(Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    pi + dtheta_fd) - Modelica.Blocks.Tables.Internal.getTable1DValueNoDer2(tableID_b, 1,
    pi - dtheta_fd))/(2*dtheta_fd)/nonDimCurve.tCCF "Reference dWB/dtheta at shut-off (= dWB_pi)";
  final parameter Real dWBu0=if use_powerCurve then dbeta_pts[1] - beta_pts[1]*2*v_pts[1]/(1 +
    v_pts[1]^2) elseif shutOffBand then dWBr_pi else dbeta_b - (beta_b - f_curve)*2*v_pts[1]/(1 +
    v_pts[1]^2) "User dWB/dtheta at the arc start";
  final parameter Real dH0=dWHu0 - dWHr0 "Head slope mismatch at the arc start";
  final parameter Real dH1=dWHu1 - dWHr1 "Head slope mismatch at the arc end";
  final parameter Real dB0=dWBu0 - dWBr0 "Torque slope mismatch at the arc start";
  final parameter Real dB1=dWBu1 - dWBr1 "Torque slope mismatch at the arc end";
  final parameter SI.Power W_curve_nominal=if use_curve and use_powerCurve then
      Modelica.Math.Vectors.interpolate(V_flow_curve, W_curve, V_flow_nominal) else 0
    "Shaft power of W_curve at the rated flow (use_powerCurve)";

equation
  assert(eta_nominal > 0,
    "Pump_FourQuadrant: eta_nominal must be > 0 (from a user curve: its efficiency or shaft power at the rated flow)");
  // Closed, the flow is exactly 0, and without storage (V = 0) the enthalpy rise divides by m_flow_small there
  assert(not checkValve or m_flow_small > 0,
    "Pump_FourQuadrant: with checkValve = true, m_flow_small must be > 0 (the closed valve holds the flow at exactly 0)");
  if use_curve then
    assert(n >= 2, "Pump_FourQuadrant: the user curve needs at least 2 points");
    assert(not use_powerCurve or W_curve_nominal > 0,
      "Pump_FourQuadrant: with use_powerCurve = true, give W_curve: the shaft power at the rated flow must be > 0");
    // Reverse points (flow < 0 at rated speed): efficiency means nothing
    // there, so the whole curve is then given as shaft power (one data kind per curve, no new
    // parameter); and the head must not fall as the reverse flow grows (dh/dv <= 0 for v < 0, on the
    // spline: at the points and at its inflection points, Functions.maxSlopeReverse), since dh/dv > 0
    // is a negative resistance (a valve closing at rated speed then oscillated and failed)
    assert(v_pts[1] >= 0 or use_powerCurve,
      "Pump_FourQuadrant: V_flow_curve has points below 0 (reverse flow): give shaft power there (use_powerCurve = true, W_curve); efficiency says nothing about the power in reverse flow");
    assert(v_pts[1] >= 0 or Functions.maxSlopeReverse(v_pts, h_pts, dh_pts) <= 100*Modelica.Constants.eps,
      "Pump_FourQuadrant: in reverse flow (V_flow_curve < 0) the head curve rises with flow somewhere (largest d(head/head_nominal)/d(V_flow/V_flow_nominal) = "
       + String(Functions.maxSlopeReverse(v_pts, h_pts, dh_pts)) + " > 0), which acts as a negative resistance: the head must not fall as the reverse flow grows");
    assert(min({v_pts[i + 1] - v_pts[i] for i in 1:n - 1}) > 0,
      "Pump_FourQuadrant: V_flow_curve must increase");
    assert(theta_band_a > 0 and theta_band_b > 0 and theta_0 - theta_band_a >= 0 and
      theta_1 + theta_band_b <= 2*pi, "Pump_FourQuadrant: a join band is empty or reaches past the table ends");
    assert(use_powerCurve or min({if v_pts[i] > 0 then eta_curve[i] else 1 for i in 1:n}) > 0,
      "Pump_FourQuadrant: eta_curve must be > 0 where the flow is > 0");
    assert(not shutOffBand or (v_eta_small > 0 and v_eta_small <= v_pts[2]),
      "Pump_FourQuadrant: v_eta_small must lie in (0, second point of the curve]");
    assert(not frictionFromCurve or min(beta_pts) > 0,
      "Pump_FourQuadrant: with curveIncludesFriction, the curve's shaft power must exceed the friction at rated speed at every point");
    assert(abs(Modelica.Math.Vectors.interpolate(v_pts, h_pts, 1) - 1) < 0.05,
      "Pump_FourQuadrant: the user curve misses the rated point by more than 5 % in head",
      AssertionLevel.warning);
  end if;

  // Inlet
  m_flow = d*V_flow;
  // Diameter scaling (affinity laws) on the rated flow, head and torque; 1 at the rated diameter
  v = V_flow/(V_flow_nominal*(diameter/diameter_nominal)^n_D);
  alpha = omega/omega_nominal;
  gamma = d/d_nominal;

  // Suter map: no division and no switch; h1 and beta1 are 0 at v = alpha = 0 whatever theta is
  theta = pi + Modelica.Math.atan2(v, alpha);
  connect(u_WH.y, WH_ref.u);
  connect(u_WB.y, WB_ref.u);
  alpha2v2 = alpha^2 + v^2;
  if use_curve then
    // Inside the arc the user's curve; outside it the reference set plus the end-point offset and
    // the slope mismatch times the distance from the arc end (value and slope matched, C1 at
    // the arc ends), fading to 0 with a C1 step (zero slope at both band ends) across the rest of
    // the quadrant. A short or linear fade made dh/dv > 0 just below shut-off when the user's
    // shut-off head exceeds the reference set's (a negative resistance: a valve closing at rated
    // speed then oscillated and failed). Continuous expressions, so noEvent.
    theta_c = noEvent(min(max(theta, theta_0), theta_1));
    s_join = noEvent(min(1, max(max((theta_0 - theta)/theta_band_a, (theta - theta_1)/
      theta_band_b), 0)));
    w_join = 1 - s_join^2*(3 - 2*s_join);
    WH = WH_ref.y[1]/nonDimCurve.hCCF + w_join*(Functions.arcValue(theta_c, v_pts, h_pts,
      dh_pts) - WH_ref.y[2]/nonDimCurve.hCCF + noEvent(if theta < theta_0 then dH0 else dH1)*(
      theta - theta_c));
    // Torque on the arc: shaft-power data splined directly; efficiency data through
    // Functions.arcTorque (power = hydraulic power/efficiency, see deta_pts), less f_curve (already
    // in beta_pts for shaft-power data)
    WB = WB_ref.y[1]/nonDimCurve.tCCF + w_join*((if use_powerCurve then Functions.arcValue(
      theta_c, v_pts, beta_pts, dbeta_pts) else Functions.arcTorque(theta_c, v_pts, h_pts,
      dh_pts, eta_curve, deta_pts, eta_nominal, shutOffBand, v_b, beta_ref_pi, dWB_pi, beta_b,
      dbeta_b) - (if frictionFromCurve then f_curve*cos(theta_c - pi)^2 else 0)) - WB_ref.y[2]/
      nonDimCurve.tCCF + noEvent(if theta < theta_0 then
      dB0 else dB1)*(theta - theta_c));
  else
    theta_c = theta;
    s_join = 1;
    w_join = 0;
    WH = WH_ref.y[1]/nonDimCurve.hCCF;
    WB = WB_ref.y[1]/nonDimCurve.tCCF;
  end if;
  dWB_pi = (WB_ref.y[4] - WB_ref.y[3])/(2*dtheta_fd)/nonDimCurve.tCCF;
  h1 = alpha2v2*WH;
  beta1 = gamma*alpha2v2*WB;
  h = degradation.h;
  beta = degradation.beta;

  // Check valve (as Modelica.Fluid.Machines.BaseClasses.PartialPump): one curve parameter s_cv for both states, so the switch is an event on
  // s_cv and no equation changes; closed, the flow is 0 and the valve takes the difference between
  // the outlet pressure and the shut-off head
  if checkValve then
    v = if s_cv > 0 then s_cv else 0;
    head = (h - (if s_cv > 0 then 0 else s_cv))*head_nominal*(diameter/diameter_nominal)^2;
  else
    s_cv = 0;
    head = h*head_nominal*(diameter/diameter_nominal)^2;
  end if;
  dp = d*Modelica.Constants.g_n*head;
  tau_hyd = beta*tau_nominal*(diameter/diameter_nominal)^(n_D + 2);

  // Drive
  connect(inputSignal, inputSignal_int);
  if not (use_port and not use_shaft) then
    inputSignal_int = 0;
  end if;
  if use_shaft then
    der(phi) = omega;
    // Friction (TRACE form), sign smoothed below alpha_small; c0 > 0 stops a tripped pump
    tau_f = tau_nominal*(c0 + c1*abs(alpha) + c2*alpha^2)*alpha/sqrt(alpha^2 + alpha_small^2);
    if J > 0 then
      tau = J*der(omega) + tau_hyd + tau_f;
    else
      tau = tau_hyd + tau_f;
    end if;
  else
    phi = 0;
    tau_f = 0;
    tau = tau_hyd;
    if controlType == "RPM" then
      omega = Modelica.Units.Conversions.from_rpm(if use_port then k_inputSignal*
        inputSignal_int else N_input);
    elseif controlType == "m_flow" then
      m_flow = if use_port then k_inputSignal*inputSignal_int else m_flow_input;
    elseif controlType == "pressure_a" then
      // As Pump_Controlled (and Pump's "pressure" with exposeState_a): the suction pressure
      port_a.p = if use_port then k_inputSignal*inputSignal_int else p_input;
    elseif controlType == "pressure_b" then
      // As Pump_Controlled (and Pump's "pressure" with exposeState_b): the discharge pressure
      port_b.p = if use_port then k_inputSignal*inputSignal_int else p_input;
    else
      assert(controlType == "dp",
        "Pump_FourQuadrant: controlType must be RPM, m_flow, pressure_a, pressure_b or dp");
      dp = if use_port then k_inputSignal*inputSignal_int else dp_input;
    end if;
  end if;

  // Power: all of it, friction included, goes into the fluid
  W = omega*(tau_hyd + tau_f);
  if not V > 0 then
    // As PartialTurboPump: below m_flow_small |m_flow| is replaced by a C1 quadratic >= m_flow_small/2
    dh = W/noEvent(if abs(m_flow) >= m_flow_small then abs(m_flow) else (m_flow^2/
      m_flow_small + m_flow_small)/2);
  end if;
  // eta_is only reports: an efficiency means something only in normal pumping (flow, pressure rise
  // and enthalpy rise all positive), so elsewhere (reverse flow, turbine, resistance) it is 0 and
  // never negative (SI.Efficiency has min = 0). noEvent: nothing reads it, so it makes no events;
  // the divisor is at least dh_small.
  eta_is = noEvent(if m_flow > 0 and dh_ideal > 0 and dh > dh_small then dh_ideal/max(dh,
    dh_small) else 0);

  annotation (defaultComponentName="pump", Documentation(info="<html>
<p>A centrifugal pump, or a group of <code>nParallel</code> identical pumps, whose head and shaft torque
come from one map that holds at any flow and any speed: normal pumping, zero flow, reverse flow, zero
speed and reverse rotation (the four quadrants), with no switch between them. A tripped pump on a shaft
can therefore coast down, be driven backwards by the circuit and run as a turbine.</p>
<p>The map is in the Suter form: h = (alpha^2 + v^2)*WH(theta) and beta = gamma*(alpha^2 + v^2)*WB(theta),
with theta = pi + atan2(v, alpha), alpha = omega/omega_nominal, v = V_flow/V_flow_nominal and
gamma = d/d_nominal; h and beta are the head and hydraulic torque over their rated values. The rated
point (<code>m_flow_nominal</code>, <code>dp_nominal</code>, <code>omega_nominal</code>,
<code>eta_nominal</code>) scales the map. The impeller diameter scales flow, head and torque by the
affinity laws (<code>diameter</code>, <code>impellerScaling</code>).</p>
<h4>Which data the pump uses where</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"3\">
<tr><th>Data given</th><th>User's data</th><th>Join</th><th>Reference set (<code>NonDimCurve</code>)</th></tr>
<tr><td>Rated point only</td><td>scales the map</td><td>none</td><td>everywhere</td></tr>
<tr><td>Rated-speed curve (<code>use_curve</code>, flows &ge; 0)</td><td>at rated speed, from the first
to the last point</td><td>from the curve's ends to zero speed, on both sides</td><td>at zero speed and
beyond (reverse rotation, turbine)</td></tr>
<tr><td>Curve with reverse-flow points (flows &lt; 0, shaft power required)</td><td>at rated speed, from
the first (reverse-flow) point to the last</td><td>as for the rated-speed curve</td><td>as for the
rated-speed curve</td></tr>
<tr><td>Own four-quadrant tables (redeclare <code>NonDimCurve</code>)</td><td>everywhere</td><td>none
(with a curve: as above)</td><td>replaced by the user's tables</td></tr>
</table>
<p>The reference sets are those of <code>BaseClasses.PumpCharacteristics.NondimensionalCurves</code>;
<code>suggestedSet</code> names the nearest by specific speed, as a hint only. The join adds the curve's
offset and slope mismatch at its ends to the reference set and fades them out smoothly across the rest
of each neighbouring quadrant, so head and torque are continuous with their slopes.</p>
<p>The curve gives the head and either the efficiency (<code>eta_curve</code>) or the shaft power
(<code>W_curve</code>, <code>use_powerCurve</code>). With efficiency, the shaft power is the hydraulic
power over the efficiency, interpolated in efficiency. Efficiency data say nothing about the power at
zero flow, so for a curve that starts at zero flow the torque below its second point (at most half the
rated flow; <code>v_eta_small</code>) runs smoothly from the reference set's shut-off torque to the
torque the efficiency gives: there the power follows the reference set, not a constant efficiency. Give
shaft power to use your data down to zero flow; it is used directly, with no blend. Points below zero
flow need shaft power, and the head there must not fall as the reverse flow grows (that would act as a
negative resistance); a curve that breaks this stops at initialization.</p>
<h4>Drive</h4>
<p>With <code>use_shaft</code> the speed follows a rotational flange (inertia <code>J</code> inside
the pump, optional friction). Without it, <code>controlType</code> sets the speed (<code>RPM</code>),
the flow per pump (<code>m_flow</code>), the absolute pressure at <code>port_a</code> or
<code>port_b</code> (<code>pressure_a</code>, <code>pressure_b</code>) or the pressure rise
(<code>dp</code>), from a parameter or from <code>inputSignal</code> (<code>use_port</code>); the speed
is then solved from the map. <code>N</code> is the speed in rpm, <code>W</code> the shaft power of
one pump and <code>W_total</code> that of all <code>nParallel</code> pumps. All shaft power, friction
included, goes into the fluid. The efficiency <code>eta_is</code> is reported only in normal pumping
(flow, pressure rise and enthalpy rise above <code>dh_small</code> all positive) and is 0 elsewhere: an
efficiency has no meaning in reverse flow, as a resistance or as a turbine.</p>
<p>Shaft friction, tau_f = tau_nominal*(c0 + c1*|alpha| + c2*alpha^2) with its sign smoothed near zero
speed, is off by default (<code>c0 = c1 = c2 = 0</code>). The rated data (<code>eta_nominal</code>, or
the user's shaft-power or efficiency curve) are total pump data and already contain the bearing and
seal losses at rated speed; a default friction would count them twice. Set the friction only from
low-speed data, such as a coast-down test. With a user curve, <code>curveIncludesFriction</code> then
takes the friction at rated speed out of the curve, so that the shaft power at rated speed stays the
curve's. Without friction, a tripped pump that nothing else holds keeps turning, slower and slower.</p>
<h4>Check valve</h4>
<p>By default the pump has no check valve: the map gives a stopped or reversed pump its resistance.
With <code>checkValve</code> an ideal check valve inside the pump stops all reverse flow. A pump that
cannot reach the outlet pressure then holds zero flow, and the valve takes the difference between the
outlet pressure and the pump's head at zero flow. The valve opens and closes at events (the solver
stops and restarts there). A pump that turns against the closed valve still takes shaft power; with a
fluid volume <code>V</code> all of it heats the fluid the pump holds. For a check valve with a
resistance of its own, put one in series (<code>TRANSFORM.Fluid.Valves.CheckValve</code>). A flow or
pressure set point (<code>controlType</code> <code>m_flow</code>, <code>dp</code>, <code>pressure_a</code>
or <code>pressure_b</code>) must be one the closed valve allows, with no reverse flow; otherwise the
solve fails.</p>
<h4>Density</h4>
<p>The flow, the head-to-pressure conversion and gamma use the density at the discharge pressure with
the inlet's enthalpy and composition, as Modelica.Fluid's pumps. For a liquid this differs from the
inlet density only by the compressibility times the pump's rise. The class is meant for liquids; for
gases use a compressor model.</p>
<h4>Slots</h4>
<p><code>Degradation</code> changes the map's head and torque, for example for cavitation or a
two-phase inlet; the default changes nothing. <code>Monitoring</code> computes values for the user to
read; <code>Monitoring.NPSH</code> gives <code>monitoring.NPSHa</code> for media with a saturation
pressure, while the pump itself takes any medium. Both are in
<code>BaseClasses.PumpCharacteristics.FourQuadrant</code>.</p>
<h4>Optional ports</h4>
<p>All off by default: a heat port (<code>use_HeatPort</code>), a trace-substance port
(<code>use_TraceMassPort</code>) and extra fluid ports at the fluid held in the pump
(<code>use_FluidPorts</code>, which needs <code>V &gt; 0</code>). Without a volume the heat and trace
substances go into the fluid leaving and are regularized below <code>m_flow_small</code>;
<code>Q_lost</code> and <code>mC_lost</code> report what the flow does not carry. They are described in
<code>BaseClasses.PartialPump_Simple</code>.</p>
<h4>Options not offered</h4>
<ul>
<li><code>exposeState_a</code>, <code>exposeState_b</code>: with <code>V</code> = 0 the pump has no
pressure state; with <code>V</code> &gt; 0 the pressure of the fluid it holds, at <code>port_b</code>,
is a state. Put a flow element (a resistance or a pipe) between the pump and a volume, not the volume
directly. A set pressure at a port is <code>pressure_a</code> or <code>pressure_b</code>.</li>
</ul>
</html>"));
end Pump_FourQuadrant;
