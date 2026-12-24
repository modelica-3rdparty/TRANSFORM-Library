within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialPump_nom "Base model for centrifugal pumps with flow from head"
  extends PartialPump_Simple(final allowFlowReversal=not
        flowChar.checkValve, final m_flow_band=m_flow_small);

  import         Modelica.Units.NonSI;

  input SI.Length diameter=diameter_nominal "Impeller diameter"
    annotation (Dialog(group="Inputs"));

  replaceable model FlowChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve
    constrainedby TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PartialFlowChar
    "Head vs. Volumetric flow rate" annotation (Dialog(group="Characteristics: Based on single pump nominal conditions"),
      choicesAllMatching=true);
  FlowChar flowChar(
    redeclare final package Medium = Medium,
    final dp=dp,
    final state=state_a,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal,
    final V_flow_start=V_flow_start,
    final head_start=head_start,
    final V_flow_nominal=V_flow_nominal,
    final head_nominal=head_nominal) "Flow characteristic"
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));
  parameter Boolean use_powerCharacteristic=false
    "= true to use PowerChar, false to use EfficiencyChar" annotation (Evaluate=
        true, Dialog(group=
          "Characteristics: Based on single pump nominal conditions"));
  replaceable model PowerChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.Constant
    constrainedby TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PartialPowerChar
    "Power consumption vs. Volumetric flow rate" annotation (Dialog(group=
          "Characteristics: Based on single pump nominal conditions", enable=
          use_powerCharacteristic), choicesAllMatching=true);
  PowerChar powerChar(
    redeclare final package Medium = Medium,
    final state=state_a,
    final V_flow_start=V_flow_start,
    final V_flow=V_flow,
    final V_flow_nominal=V_flow_nominal,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal,
    final d_nominal = d_nominal,
    final W_nominal=W_nominal) "Power characteristic"
    annotation (Placement(transformation(extent={{-56,84},{-44,96}})));

  replaceable model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant
    constrainedby TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.PartialEfficiencyChar
    "Efficiency vs. Volumetric flow rate" annotation (Dialog(group=
          "Characteristics: Based on single pump nominal conditions", enable=
          not use_powerCharacteristic), choicesAllMatching=true);
  EfficiencyChar efficiencyChar(
    redeclare final package Medium = Medium,
    final state=state_a,
    final V_flow_start=V_flow_start,
    final V_flow=V_flow,
    final V_flow_nominal=V_flow_nominal,
    final N=N,
    final diameter=diameter,
    final N_nominal=N_nominal,
    final impellerScaling=impellerScaling,
    final diameter_nominal=diameter_nominal) "Efficiency characteristic"
    annotation (Placement(transformation(extent={{-76,84},{-64,96}})));

  parameter NonSI.AngularVelocity_rpm N_nominal=1500 "Pump speed"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Length diameter_nominal=0.1524 "Impeller diameter"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter TRANSFORM.Fluid.Types.ImpellerScaling impellerScaling=
    TRANSFORM.Fluid.Types.ImpellerScaling.Similar
    "Affinity law for a diameter other than diameter_nominal: a similar pump or a trimmed impeller"
    annotation (Evaluate=true, Dialog(group=
          "Characteristics: Based on single pump nominal conditions"));
  parameter SI.PressureDifference dp_nominal=p_b_start - p_a_start
    "Pressure increase"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.MassFlowRate m_flow_nominal=m_flow_start/nParallel "Mass flow rate"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));
  parameter SI.Density d_nominal=d_start "Density at the nominal point; by default that of the start values, so set it"
    annotation (Dialog(group="Nominal Conditions: Single pump basis"));

  final parameter SI.VolumeFlowRate V_flow_nominal=m_flow_nominal/d_nominal "Nominal volume flow rate";
  final parameter SI.Height head_nominal=dp_nominal/(d_nominal*Modelica.Constants.g_n) "Nominal head";

  final parameter SI.Density d_start=Medium.density_phX(
      p_a_start,
      h_a_start,
      X_start) "Start density";
  final parameter SI.Power W_nominal = V_flow_nominal*dp_nominal "Nominal hydraulic power";

  final parameter SI.VolumeFlowRate V_flow_start=m_flow_start/nParallel/d_start "Start volume flow rate of one pump";
  final parameter SI.Height head_start=(p_b_start - p_a_start)/Modelica.Constants.g_n
      /d_start "Start head";

  parameter SI.MassFlowRate m_flow_small(min=0)=0.01*m_flow_nominal
    "Without storage (V = 0) and with use_powerCharacteristic = true the enthalpy rise is regularized where |m_flow| is below this value, and with V = 0 the heat and trace substances of the optional ports; 0 for none (dh is then singular at zero flow)"
    annotation (Dialog(tab="Advanced"));

  NonSI.AngularVelocity_rpm N(start=N_nominal) "Shaft rotational speed";

  SI.Temperature T_inlet=Medium.temperature(state_a) "Inlet temperature";
  SI.Pressure p_inlet=port_a.p "Inlet pressure";
  SI.Density d_inlet=Medium.density(state_a) "Inlet density";

  SI.VolumeFlowRate V_flow=flowChar.V_flow "Volume flow rate of one pump";
  SI.Height head(start=head_start)=flowChar.head "Pump head";

equation

  if use_powerCharacteristic then
    W = powerChar.W;
    if not V > 0 then
      // Without storage: enthalpy rise W/|m_flow| for |m_flow| >= m_flow_small; below it |m_flow|
      // is replaced by the C1 quadratic (m_flow^2/m_flow_small + m_flow_small)/2 >= m_flow_small/2,
      // so dh stays finite at zero flow. With m_flow_small = 0 the divisor is |m_flow|.
      dh = W/noEvent(if abs(m_flow) >= m_flow_small then abs(m_flow) else (m_flow^2/
        m_flow_small + m_flow_small)/2);
    end if;
    // Efficiency, an output only
    eta_is = noEvent(if abs(dh) > dh_small then dh_ideal/dh else 0);
  else
    eta_is = efficiencyChar.eta;
    assert(eta_is > 0, "The efficiency characteristic gives no positive efficiency at this flow (eta_is = "
      + String(eta_is) + ", for example at zero or reverse flow), and the shaft power follows from it. "
      + "Use a power characteristic (use_powerCharacteristic = true) or an efficiency curve with "
      + "positive values at these flows.");
    if V > 0 then
      // Shaft power from the efficiency, positive in both flow directions as without storage
      W*eta_is = abs(m_flow)*dh_ideal;
    else
      // The enthalpy rise follows from the efficiency, and the energy balance gives W
      dh*eta_is = dh_ideal;
      0 = Ub;
    end if;
  end if;

  V_flow=m_flow/d_inlet;

end PartialPump_nom;
