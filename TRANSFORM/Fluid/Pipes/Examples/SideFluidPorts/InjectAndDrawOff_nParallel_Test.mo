within TRANSFORM.Fluid.Pipes.Examples.SideFluidPorts;
model InjectAndDrawOff_nParallel_Test
  "InjectAndDrawOff_Test for one pipe and for three parallel pipes carrying three times the flows"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT "Liquid water";
  parameter Real nParallel=3 "# of parallel pipes in pipe_n";
  parameter SI.MassFlowRate m_flow_main=1 "Main flow in at port_a, per pipe";
  parameter SI.Temperature T_main=300 "Main flow temperature";
  parameter SI.MassFlowRate m_flow_inject=0.5 "Injected flow after the ramp, per pipe";
  parameter SI.Temperature T_inject=350 "Injected water temperature";
  parameter SI.AbsolutePressure p_out=1e5 "Outlet pressure";
  parameter SI.AbsolutePressure p_drawOff=0.8e5 "Pressure behind the draw-off resistances";
  parameter SItf.HydraulicResistance R_drawOff=5e4 "Draw-off resistance of one pipe";
  final parameter SI.SpecificEnthalpy h_mix=(m_flow_main*Medium.specificEnthalpy_pT(p_out, T_main)
       + m_flow_inject*Medium.specificEnthalpy_pT(p_out, T_inject))/(m_flow_main + m_flow_inject)
    "Flow-weighted mix of main and injected water";
  SI.Mass m=pipe_n.nParallel*sum(pipe_n.ms) "Water in the parallel pipes";
  parameter SI.Mass m_0(fixed=false) "Water in the parallel pipes at the start";
  SI.Mass m_net(min=-Modelica.Constants.inf, start=0, fixed=true)
    "Integral of the mass flows into the ports of pipe_n";
  SI.Energy U=pipe_n.nParallel*sum(pipe_n.Us) "Internal energy of the water in the parallel pipes";
  parameter SI.Energy U_0(fixed=false) "Internal energy at the start, parallel pipes";
  SI.Energy E_net(start=0, fixed=true)
    "Integral of the enthalpy flows into the ports of pipe_n and of its work term";
  SItf.NonDim massError=(m_net - (m - m_0))/max(abs(m - m_0), 1e-6)
    "Mass in minus out minus stored, over stored, parallel pipes";
  SItf.NonDim energyError=(E_net - (U - U_0))/max(abs(U - U_0), 1)
    "Energy in minus out minus stored, over stored, parallel pipes";
  SItf.NonDim drawOffRatio=pipe_n.fluidPorts[2].m_flow/pipe_1.fluidPorts[2].m_flow
    "Draw-off port flow, parallel pipes over one pipe";
  SItf.NonDim drawOffRatio_perPipe=pipe_n.m_flows_V[4]/pipe_1.m_flows_V[4]
    "Draw-off flow into one of the parallel pipes over that of the single pipe";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_1(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05,
        length=5,
        nV=5),
    iVs={2,4},
    p_a_start=p_out + 1e3,
    p_b_start=p_out,
    T_a_start=T_main,
    m_flow_a_start=m_flow_main,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial)
    "One pipe with a side port on volume 2 and one on volume 4"
    annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main_1(
    redeclare package Medium = Medium,
    m_flow=m_flow_main,
    T=T_main,
    nPorts=1) "Main flow in"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  Modelica.Blocks.Sources.Ramp m_flow_injectRamp_1(
    height=m_flow_inject,
    duration=10,
    startTime=10) "Injected flow"
    annotation (Placement(transformation(extent={{-100,60},{-80,80}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inject_1(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T_inject,
    nPorts=1) "Warm water into volume 2"
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance_1(
    redeclare package Medium = Medium,
    R=R_drawOff) "Resistance between volume 4 and the draw-off"
    annotation (Placement(transformation(extent={{30,60},{50,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drawOff_1(
    redeclare package Medium = Medium,
    p=p_drawOff,
    T=T_main,
    nPorts=1) "Water drawn off volume 4"
    annotation (Placement(transformation(extent={{90,60},{70,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_1(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_main,
    nPorts=1) "Pipe outlet"
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_n(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05,
        length=5,
        nV=5),
    nParallel=nParallel,
    iVs={2,4},
    p_a_start=p_out + 1e3,
    p_b_start=p_out,
    T_a_start=T_main,
    m_flow_a_start=nParallel*m_flow_main,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial)
    "nParallel pipes with a side port on volume 2 and one on volume 4"
    annotation (Placement(transformation(extent={{-20,-70},{20,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main_n(
    redeclare package Medium = Medium,
    m_flow=nParallel*m_flow_main,
    T=T_main,
    nPorts=1) "Main flow in"
    annotation (Placement(transformation(extent={{-80,-60},{-60,-40}})));
  Modelica.Blocks.Sources.Ramp m_flow_injectRamp_n(
    height=nParallel*m_flow_inject,
    duration=10,
    startTime=10) "Injected flow"
    annotation (Placement(transformation(extent={{-100,-20},{-80,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inject_n(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T_inject,
    nPorts=1) "Warm water into volume 2"
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance_n(
    redeclare package Medium = Medium,
    R=R_drawOff/nParallel) "Resistance between volume 4 and the draw-off"
    annotation (Placement(transformation(extent={{30,-20},{50,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drawOff_n(
    redeclare package Medium = Medium,
    p=p_drawOff,
    T=T_main,
    nPorts=1) "Water drawn off volume 4"
    annotation (Placement(transformation(extent={{90,-20},{70,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_n(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_main,
    nPorts=1) "Pipe outlet"
    annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={drawOffRatio,drawOffRatio_perPipe,pipe_n.mediums[5].h,pipe_1.mediums[5].h,massError,energyError},
    x_reference={nParallel,1,h_mix,h_mix,0,0})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
initial equation
  m_0 = m;
  U_0 = U;
equation
  der(m_net) = pipe_n.port_a.m_flow + pipe_n.port_b.m_flow + sum(pipe_n.fluidPorts.m_flow);
  der(E_net) = pipe_n.port_a.m_flow*actualStream(pipe_n.port_a.h_outflow) + pipe_n.port_b.m_flow*
    actualStream(pipe_n.port_b.h_outflow) + sum(pipe_n.fluidPorts[i].m_flow*actualStream(pipe_n.fluidPorts[i].h_outflow)
    for i in 1:pipe_n.nFluidPorts) + pipe_n.nParallel*sum(pipe_n.Wb_flows);
  connect(main_1.ports[1], pipe_1.port_a)
    annotation (Line(points={{-60,30},{-20,30}}, color={0,127,255}));
  connect(pipe_1.port_b, outlet_1.ports[1])
    annotation (Line(points={{20,30},{60,30}}, color={0,127,255}));
  connect(m_flow_injectRamp_1.y, inject_1.m_flow_in)
    annotation (Line(points={{-79,70},{-70,70},{-70,78},{-60,78}}, color={0,0,127}));
  connect(inject_1.ports[1], pipe_1.fluidPorts[1])
    annotation (Line(points={{-40,70},{8,70},{8,40}}, color={0,127,255}));
  connect(pipe_1.fluidPorts[2], drawOffResistance_1.port_a)
    annotation (Line(points={{8,40},{8,55},{20,55},{20,70},{33,70}}, color={0,127,255}));
  connect(drawOffResistance_1.port_b, drawOff_1.ports[1])
    annotation (Line(points={{47,70},{70,70}}, color={0,127,255}));
  connect(main_n.ports[1], pipe_n.port_a)
    annotation (Line(points={{-60,-50},{-20,-50}}, color={0,127,255}));
  connect(pipe_n.port_b, outlet_n.ports[1])
    annotation (Line(points={{20,-50},{60,-50}}, color={0,127,255}));
  connect(m_flow_injectRamp_n.y, inject_n.m_flow_in)
    annotation (Line(points={{-79,-10},{-70,-10},{-70,-2},{-60,-2}}, color={0,0,127}));
  connect(inject_n.ports[1], pipe_n.fluidPorts[1])
    annotation (Line(points={{-40,-10},{8,-10},{8,-40}}, color={0,127,255}));
  connect(pipe_n.fluidPorts[2], drawOffResistance_n.port_a)
    annotation (Line(points={{8,-40},{8,-25},{20,-25},{20,-10},{33,-10}}, color={0,127,255}));
  connect(drawOffResistance_n.port_b, drawOff_n.ports[1])
    annotation (Line(points={{47,-10},{70,-10}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Tolerance=1e-09), Documentation(info="<html>
<p>The scenario of <code>InjectAndDrawOff_Test</code> twice: <code>pipe_1</code> is one pipe, <code>pipe_n</code> stands for <code>nParallel</code> = 3 pipes and gets three times every flow (its draw-off resistance is a third). The flows at the side ports of <code>pipe_n</code>, like those at <code>port_a</code> and <code>port_b</code>, are those of all parallel pipes together, so each of its pipes behaves as <code>pipe_1</code>.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Draw-off port flow, parallel pipes over one pipe</td><td><code>drawOffRatio</code></td><td><code>nParallel</code></td></tr>
<tr><td>Draw-off flow into one of the parallel pipes over that of the single pipe</td><td><code>drawOffRatio_perPipe</code></td><td>1</td></tr>
<tr><td>Outlet volume specific enthalpy, parallel pipes</td><td><code>pipe_n.mediums[5].h</code></td><td><code>h_mix</code></td></tr>
<tr><td>Outlet volume specific enthalpy, one pipe</td><td><code>pipe_1.mediums[5].h</code></td><td><code>h_mix</code></td></tr>
<tr><td>Mass balance error over the stored change, parallel pipes</td><td><code>massError</code></td><td>0</td></tr>
<tr><td>Energy balance error over the stored change, parallel pipes</td><td><code>energyError</code></td><td>0</td></tr>
</table>
</html>"));
end InjectAndDrawOff_nParallel_Test;
