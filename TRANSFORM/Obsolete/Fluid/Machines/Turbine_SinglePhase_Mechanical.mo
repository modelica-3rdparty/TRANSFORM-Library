within TRANSFORM.Obsolete.Fluid.Machines;
model Turbine_SinglePhase_Mechanical "Single-phase turbine model with a flow characteristic"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialTurbine(final eta_is=1.0,
      eta_mech=1.0);
extends TRANSFORM.Icons.ObsoleteModel;
  import         Modelica.Units.NonSI;

  replaceable model FlowChar =
      TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.TurbineCharacteristics.Flow.HyperbolicTangent
    constrainedby TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.TurbineCharacteristics.Flow.PartialFlowChar
    "Flow characteristics" annotation (Dialog(group="Characteristics: Based on single turbine nominal conditions"),
      choicesAllMatching=true);
  FlowChar flowChar(
    redeclare final package Medium = Medium,
    final PR=PR,
    final state=state_a,
    final N=N,
    final N_nominal=N_nominal,
    final m_flow_nominal=m_flow_nominal,
    final T_nominal = T_nominal,
    final p_nominal = p_a_start,
    final PR_nominal = PR_nominal)
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));

  parameter NonSI.AngularVelocity_rpm N_nominal=1500 "Speed"
    annotation (Dialog(group="Nominal Conditions: Single turbine basis"));
    parameter SI.Temperature T_nominal = Medium.temperature(Medium.setState_phX(p_a_start,h_a_start,X_start));

  parameter SItf.NonDim PR_nominal=p_b_start/p_a_start
    "Pressure ratio (p_b/p_a)"
    annotation (Dialog(group="Nominal Conditions: Single turbine basis"));
  parameter SI.MassFlowRate m_flow_nominal=m_flow_start "Mass flow rate"
    annotation (Dialog(group="Nominal Conditions: Single turbine basis"));
//   parameter SI.Density d_nominal=Medium.density(Medium.setState_phX(p_a_start,h_a_start,X_start)) "Density"
//     annotation (Dialog(group="Nominal Conditions: Single turbine basis"));

  NonSI.AngularVelocity_rpm N "Shaft rotational speed";
  Real PR "port_b.p/port_a.p pressure ratio";
  SI.Temperature T_inlet=Medium.temperature(state_a);
  SI.Pressure p_inlet=port_a.p;
  SI.Density d_inlet=Medium.density(state_a);

equation
  omega = N*2*Modelica.Constants.pi/60;
  m_flow = flowChar.m_flow;
  PR = port_b.p/port_a.p;

  annotation(obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola",
  Documentation(info="<html>
<p>Obsolete: its flow is wrong. The corrected flow is divided by both pressures, and the flow characteristic limits every turbine to a corrected flow of 1 kg/s. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola</code>.</p>
</html>"), defaultComponentName="turbine");
end Turbine_SinglePhase_Mechanical;
