within TRANSFORM.Fluid.Pipes.Examples.FluidConduction;
model nParallel_Test
  "Conduction between two held end volumes for one pipe and for three parallel pipes"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium "Liquid sodium with constant properties";
  final parameter SI.ThermalConductivity k=Medium.lambda_const "Conductivity of the fluid";
  parameter Real nParallel=3 "# of parallel pipes in pipe_n";
  parameter SI.Temperature T_hot=600 "Temperature that holds the first volume";
  parameter SI.Temperature T_cold=500 "Temperature that holds the last volume and start temperature";
  parameter SI.AbsolutePressure p=1e5 "Pressure";
  parameter SI.Length dimension=0.5 "Hydraulic diameter";
  parameter SI.PressureDifference dp_nominal=10 "Nominal pressure loss";
  parameter SI.MassFlowRate m_flow_nominal=0.1 "Mass flow rate for dp_nominal";
  parameter SI.ThermalResistance R_hold=1e-4 "Resistance between a held volume and its temperature, one pipe";
  parameter SI.Length lengths[6]=fill(0.05, 6) "Volume lengths";
  parameter SI.Area crossAreas[6]={0.3,0.3,0.2,0.1,0.1,0.15} "Cross-sectional areas, one pipe";
  final parameter SI.ThermalResistance Rs[6]=lengths ./ (k*crossAreas)
    "Resistance of each whole volume, one pipe";
  final parameter SI.HeatFlowRate Q_flow=(T_hot - T_cold)/(2*R_hold + sum(Rs) - Rs[1]/2 - Rs[6]/2)
    "Heat flow between the held temperatures, one pipe";
  final parameter SI.Temperature T_4=T_hot - Q_flow*(R_hold + Rs[1]/2 + Rs[2] + Rs[3] + Rs[4]/2)
    "Volume 4";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_1(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=6,
        crossAreas=crossAreas,
        dimensions=fill(dimension, 6),
        dlengths=lengths),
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
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "One pipe"
    annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_n(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=6,
        crossAreas=crossAreas,
        dimensions=fill(dimension, 6),
        dlengths=lengths),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=nParallel*m_flow_nominal),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    use_HeatTransfer=true,
    nParallel=nParallel,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    T_a_start=T_cold,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "nParallel pipes"
    annotation (Placement(transformation(extent={{-20,-70},{20,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_1(T=T_hot) "Holds volume 1"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_hot_1(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cold_1(T=T_cold) "Holds volume 6"
    annotation (Placement(transformation(extent={{100,50},{80,70}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_cold_1(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{70,50},{50,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_n(T=T_hot) "Holds volume 1"
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_hot_n(R_val=R_hold/nParallel)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-70,-30},{-50,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cold_n(T=T_cold) "Holds volume 6"
    annotation (Placement(transformation(extent={{100,-30},{80,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_cold_n(R_val=R_hold/nParallel)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{70,-30},{50,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_1(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_n(
    redeclare package Medium = Medium,
    p=p,
    T=T_cold,
    nPorts=1) "Sets the pressure; the other end is closed, so nothing flows"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={hold_cold_1.port_b.Q_flow,hold_cold_n.port_b.Q_flow,pipe_1.fluidConduction.Q_flows[5],pipe_n.fluidConduction.Q_flows[5],pipe_1.mediums[4].T,pipe_n.mediums[4].T},
    x_reference={Q_flow,nParallel*Q_flow,Q_flow,Q_flow,T_4,T_4})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
equation
  connect(T_hot_1.port, hold_hot_1.port_a)
    annotation (Line(points={{-80,60},{-67,60}}, color={191,0,0}));
  connect(hold_hot_1.port_b, pipe_1.heatPorts[1, 1])
    annotation (Line(points={{-53,60},{0,60},{0,40}}, color={191,0,0}));
  connect(T_cold_1.port, hold_cold_1.port_a)
    annotation (Line(points={{80,60},{67,60}}, color={191,0,0}));
  connect(hold_cold_1.port_b, pipe_1.heatPorts[6, 1])
    annotation (Line(points={{53,60},{0,60},{0,40}}, color={191,0,0}));
  connect(T_hot_n.port, hold_hot_n.port_a)
    annotation (Line(points={{-80,-20},{-67,-20}}, color={191,0,0}));
  connect(hold_hot_n.port_b, pipe_n.heatPorts[1, 1])
    annotation (Line(points={{-53,-20},{0,-20},{0,-40}}, color={191,0,0}));
  connect(T_cold_n.port, hold_cold_n.port_a)
    annotation (Line(points={{80,-20},{67,-20}}, color={191,0,0}));
  connect(hold_cold_n.port_b, pipe_n.heatPorts[6, 1])
    annotation (Line(points={{53,-20},{0,-20},{0,-40}}, color={191,0,0}));
  connect(boundary_1.ports[1], pipe_1.port_a)
    annotation (Line(points={{-40,30},{-20,30}}, color={0,127,255}));
  connect(boundary_n.ports[1], pipe_n.port_a)
    annotation (Line(points={{-40,-50},{-20,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=4000, Tolerance=1e-09), Documentation(info="<html>
<p>A closed pipe of sodium without flow, its cross-sectional area varying along the pipe, with the first and the last volume each held near a temperature through a small resistance: <code>pipe_1</code> is one pipe, <code>pipe_n</code> stands for <code>nParallel</code> = 3 pipes, and its two resistances are a third. The heat flow at the heat ports of <code>pipe_n</code> is that of all pipes together; the heat flow rates <code>fluidConduction.Q_flows</code> are those of one pipe.</p>
<h4>What to look at</h4>
<p>Each of the parallel pipes behaves as <code>pipe_1</code>, also on the way to the steady state, so three times the heat of <code>pipe_1</code> passes through <code>pipe_n</code>.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Heat flow out of volume 6, one pipe</td><td><code>hold_cold_1.port_b.Q_flow</code></td><td><code>Q_flow</code></td></tr>
<tr><td>Heat flow out of volume 6, parallel pipes together</td><td><code>hold_cold_n.port_b.Q_flow</code></td><td><code>nParallel*Q_flow</code></td></tr>
<tr><td>Heat flow from volume 5 to 6, one pipe</td><td><code>pipe_1.fluidConduction.Q_flows[5]</code></td><td><code>Q_flow</code></td></tr>
<tr><td>Heat flow from volume 5 to 6, per parallel pipe</td><td><code>pipe_n.fluidConduction.Q_flows[5]</code></td><td><code>Q_flow</code></td></tr>
<tr><td>Temperature of volume 4, one pipe</td><td><code>pipe_1.mediums[4].T</code></td><td><code>T_4</code></td></tr>
<tr><td>Temperature of volume 4, parallel pipes</td><td><code>pipe_n.mediums[4].T</code></td><td><code>T_4</code></td></tr>
</table>
</html>"));
end nParallel_Test;
