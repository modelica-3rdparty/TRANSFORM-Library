within TRANSFORM.Fluid.Pipes.Examples.SideFluidPorts;
model WithWall_Test
  "Warm water injected into volume 2 of a pipe with a wall through the side port of GenericPipe_withWall"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT "Liquid water";
  package Material = TRANSFORM.Media.Solids.SS316 "Pipe wall";
  parameter SI.MassFlowRate m_flow_main=1 "Main flow in at port_a";
  parameter SI.Temperature T_main=300 "Main flow and initial wall temperature";
  parameter SI.MassFlowRate m_flow_inject=0.5 "Injected flow after the ramp";
  parameter SI.Temperature T_inject=350 "Injected water temperature";
  parameter SI.AbsolutePressure p_out=1e5 "Outlet pressure";
  final parameter SI.SpecificEnthalpy h_mix=(m_flow_main*Medium.specificEnthalpy_pT(p_out, T_main)
       + m_flow_inject*Medium.specificEnthalpy_pT(p_out, T_inject))/(m_flow_main + m_flow_inject)
    "Flow-weighted mix of main and injected water";
  SI.Mass m=sum(pipe.pipe.ms) "Water in the pipe";
  parameter SI.Mass m_0(fixed=false) "Water in the pipe at the start";
  SI.Mass m_net(min=-Modelica.Constants.inf, start=0, fixed=true)
    "Integral of the mass flows into the pipe's ports";
  SI.Energy U=sum(pipe.pipe.Us) + sum(pipe.wall.Us) "Internal energy of the water and the wall";
  parameter SI.Energy U_0(fixed=false) "Internal energy at the start";
  SI.Energy E_net(start=0, fixed=true)
    "Integral of the enthalpy flows into the pipe's ports and of the work term";
  SItf.NonDim massError=(m_net - (m - m_0))/max(abs(m - m_0), 1e-6)
    "Mass in minus out minus stored, over stored";
  SItf.NonDim energyError=(E_net - (U - U_0))/max(abs(U - U_0), 1)
    "Energy in minus out minus stored, over stored";
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe(
    redeclare package Medium = Medium,
    redeclare package Material = Material,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (
        dimension=0.05,
        length=5,
        th_wall=0.003,
        nV=5,
        nR=2),
    iVs={2},
    p_a_start=p_out + 1e3,
    p_b_start=p_out,
    T_a_start=T_main,
    m_flow_a_start=m_flow_main,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=T_main,
    T_a2_start=T_main)
    "Horizontal pipe with an adiabatic outer wall face and a side port on volume 2"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main(
    redeclare package Medium = Medium,
    m_flow=m_flow_main,
    T=T_main,
    nPorts=1) "Main flow in"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Sources.Ramp m_flow_injectRamp(
    height=m_flow_inject,
    duration=10,
    startTime=10) "Injected flow"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inject(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T_inject,
    nPorts=1) "Warm water into volume 2"
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_main,
    nPorts=1) "Pipe outlet"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={pipe.pipe.mediums[5].h,massError,energyError},
    x_reference={h_mix,0,0})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
initial equation
  m_0 = m;
  U_0 = U;
equation
  der(m_net) = pipe.port_a.m_flow + pipe.port_b.m_flow + sum(pipe.fluidPorts.m_flow);
  der(E_net) = pipe.port_a.m_flow*actualStream(pipe.port_a.h_outflow) + pipe.port_b.m_flow*
    actualStream(pipe.port_b.h_outflow) + sum(pipe.fluidPorts[i].m_flow*actualStream(pipe.fluidPorts[i].h_outflow)
    for i in 1:size(pipe.fluidPorts, 1)) + sum(pipe.pipe.Wb_flows);
  connect(main.ports[1], pipe.port_a)
    annotation (Line(points={{-60,0},{-20,0}}, color={0,127,255}));
  connect(pipe.port_b, outlet.ports[1])
    annotation (Line(points={{20,0},{60,0}}, color={0,127,255}));
  connect(m_flow_injectRamp.y, inject.m_flow_in)
    annotation (Line(points={{-79,60},{-70,60},{-70,68},{-60,68}}, color={0,0,127}));
  connect(inject.ports[1], pipe.fluidPorts[1])
    annotation (Line(points={{-40,60},{8,60},{8,10}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Tolerance=1e-08), Documentation(info="<html>
<p>A horizontal pipe of five volumes inside a 3 mm stainless steel wall with an adiabatic outer face carries 1 kg/s of water at 300 K. From 10 s to 20 s an injection into volume 2 (<code>pipe.fluidPorts[1]</code>) ramps up to 0.5 kg/s of water at 350 K. The water and the wall warm up, and at the end the outlet volume's specific enthalpy is the flow-weighted mix of the two flows, <code>h_mix</code>, computed from the parameters.</p>
<h4>What to look at</h4>
<p><code>massError</code> and <code>energyError</code> compare what entered through all ports (and the work term <code>pipe.pipe.Wb_flows</code>) with what the water and the wall stored.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Outlet volume specific enthalpy</td><td><code>pipe.pipe.mediums[5].h</code></td><td><code>h_mix</code></td></tr>
<tr><td>Mass balance error over the stored change</td><td><code>massError</code></td><td>0</td></tr>
<tr><td>Energy balance error over the stored change</td><td><code>energyError</code></td><td>0</td></tr>
</table>
</html>"));
end WithWall_Test;
