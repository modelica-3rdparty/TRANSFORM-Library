within TRANSFORM.Fluid.Pipes.Examples.FluidConduction;
model SteadyConduction_Test
  "Conduction between two held end volumes without flow, with uneven volumes and a stepped area"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium "Liquid sodium with constant properties";
  final parameter SI.ThermalConductivity k=Medium.lambda_const "Conductivity of the fluid";
  parameter SI.Temperature T_hot=600 "Temperature that holds the first volume";
  parameter SI.Temperature T_cold=500 "Temperature that holds the last volume and start temperature";
  parameter SI.AbsolutePressure p=1e5 "Pressure";
  parameter SI.Length dimension=0.5 "Hydraulic diameter";
  parameter SI.PressureDifference dp_nominal=10 "Nominal pressure loss";
  parameter SI.MassFlowRate m_flow_nominal=0.1 "Mass flow rate for dp_nominal";
  parameter SI.ThermalResistance R_hold=1e-4 "Resistance between a held volume and its temperature";
  parameter SI.Length lengths_3[3]={0.05,0.2,0.1} "Volume lengths, three volumes";
  parameter SI.Area crossAreas_3[3]={0.3,0.3,0.1} "Cross-sectional areas, three volumes";
  parameter SI.Length lengths_5[5]={0.02,0.12,0.05,0.08,0.04} "Volume lengths, five volumes";
  parameter SI.Area crossAreas_5[5]={0.3,0.3,0.1,0.1,0.2} "Cross-sectional areas, five volumes";
  parameter SI.ThermalConductivity k_add_5[5]={0,10,20,30,40} "Added conductivities, five volumes";
  final parameter SI.ThermalResistance Rs_3[3]=lengths_3 ./ (k*crossAreas_3)
    "Resistance of each whole volume, three volumes";
  final parameter SI.ThermalResistance Rs_5[5]=lengths_5 ./ ((fill(k, 5) + k_add_5) .* crossAreas_5)
    "Resistance of each whole volume, five volumes";
  final parameter SI.HeatFlowRate Q_flow_3=(T_hot - T_cold)/(2*R_hold + sum(Rs_3) - Rs_3[1]/2 - Rs_3[3]/2)
    "Heat flow between the held temperatures, three volumes";
  final parameter SI.HeatFlowRate Q_flow_5=(T_hot - T_cold)/(2*R_hold + sum(Rs_5) - Rs_5[1]/2 - Rs_5[5]/2)
    "Heat flow between the held temperatures, five volumes";
  final parameter SI.Temperature T_3=T_hot - Q_flow_3*(R_hold + Rs_3[1]/2 + Rs_3[2]/2)
    "Middle volume, three volumes";
  final parameter SI.Temperature T_5=T_hot - Q_flow_5*(R_hold + Rs_5[1]/2 + Rs_5[2] + Rs_5[3]/2)
    "Middle volume, five volumes";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_3(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=3,
        crossAreas=crossAreas_3,
        dimensions=fill(dimension, 3),
        dlengths=lengths_3),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    use_HeatTransfer=true,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_cold,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Three volumes"
    annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_5(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=5,
        crossAreas=crossAreas_5,
        dimensions=fill(dimension, 5),
        dlengths=lengths_5),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction (k_add=k_add_5),
    use_HeatTransfer=true,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_cold,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Five volumes, with an added conductivity"
    annotation (Placement(transformation(extent={{-20,-70},{20,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_3(T=T_hot) "Holds volume 1"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_hot_3(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cold_3(T=T_cold) "Holds volume 3"
    annotation (Placement(transformation(extent={{100,50},{80,70}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_cold_3(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{70,50},{50,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_5(T=T_hot) "Holds volume 1"
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_hot_5(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-70,-30},{-50,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cold_5(T=T_cold) "Holds volume 5"
    annotation (Placement(transformation(extent={{100,-30},{80,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_cold_5(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{70,-30},{50,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_3(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_5(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={pipe_3.fluidConduction.Q_flows[1],pipe_3.fluidConduction.Q_flows[2],pipe_3.mediums[2].T,pipe_5.fluidConduction.Q_flows[1],pipe_5.fluidConduction.Q_flows[4],pipe_5.mediums[3].T},
    x_reference={Q_flow_3,Q_flow_3,T_3,Q_flow_5,Q_flow_5,T_5})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
equation
  connect(T_hot_3.port, hold_hot_3.port_a)
    annotation (Line(points={{-80,60},{-67,60}}, color={191,0,0}));
  connect(hold_hot_3.port_b, pipe_3.heatPorts[1, 1])
    annotation (Line(points={{-53,60},{0,60},{0,40}}, color={191,0,0}));
  connect(T_cold_3.port, hold_cold_3.port_a)
    annotation (Line(points={{80,60},{67,60}}, color={191,0,0}));
  connect(hold_cold_3.port_b, pipe_3.heatPorts[3, 1])
    annotation (Line(points={{53,60},{0,60},{0,40}}, color={191,0,0}));
  connect(T_hot_5.port, hold_hot_5.port_a)
    annotation (Line(points={{-80,-20},{-67,-20}}, color={191,0,0}));
  connect(hold_hot_5.port_b, pipe_5.heatPorts[1, 1])
    annotation (Line(points={{-53,-20},{0,-20},{0,-40}}, color={191,0,0}));
  connect(T_cold_5.port, hold_cold_5.port_a)
    annotation (Line(points={{80,-20},{67,-20}}, color={191,0,0}));
  connect(hold_cold_5.port_b, pipe_5.heatPorts[5, 1])
    annotation (Line(points={{53,-20},{0,-20},{0,-40}}, color={191,0,0}));
  connect(boundary_3.ports[1], pipe_3.port_a)
    annotation (Line(points={{-40,30},{-20,30}}, color={0,127,255}));
  connect(boundary_5.ports[1], pipe_5.port_a)
    annotation (Line(points={{-40,-50},{-20,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=4000, Tolerance=1e-09), Documentation(info="<html>
<p>Two closed pipes of sodium without flow, one of three and one of five volumes. The volumes have different lengths, the cross-sectional area steps, and the second pipe has an added conductivity <code>k_add</code> that differs from volume to volume. The first and the last volume are each held near a temperature through a small resistance on their heat ports. From a uniform temperature the pipes reach a steady state in which the same heat flows between all volumes.</p>
<h4>What to look at</h4>
<p>The heat flow rates <code>fluidConduction.Q_flows</code> between the volumes become equal. The resistance between the two held volumes is that of the fluid between their centers: the sum over the volumes of length/(conductivity*area), with half of each end volume.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Heat flow from volume 1 to 2, three volumes</td><td><code>pipe_3.fluidConduction.Q_flows[1]</code></td><td><code>Q_flow_3</code></td></tr>
<tr><td>Heat flow from volume 2 to 3, three volumes</td><td><code>pipe_3.fluidConduction.Q_flows[2]</code></td><td><code>Q_flow_3</code></td></tr>
<tr><td>Temperature of the middle volume, three volumes</td><td><code>pipe_3.mediums[2].T</code></td><td><code>T_3</code></td></tr>
<tr><td>Heat flow from volume 1 to 2, five volumes</td><td><code>pipe_5.fluidConduction.Q_flows[1]</code></td><td><code>Q_flow_5</code></td></tr>
<tr><td>Heat flow from volume 4 to 5, five volumes</td><td><code>pipe_5.fluidConduction.Q_flows[4]</code></td><td><code>Q_flow_5</code></td></tr>
<tr><td>Temperature of the middle volume, five volumes</td><td><code>pipe_5.mediums[3].T</code></td><td><code>T_5</code></td></tr>
</table>
</html>"));
end SteadyConduction_Test;
