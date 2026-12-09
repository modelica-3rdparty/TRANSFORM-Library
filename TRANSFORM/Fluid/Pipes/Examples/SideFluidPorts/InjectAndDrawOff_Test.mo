within TRANSFORM.Fluid.Pipes.Examples.SideFluidPorts;
model InjectAndDrawOff_Test
  "Warm water injected into volume 2 of a pipe, water drawn off volume 4 through a resistance"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT "Liquid water";
  parameter SI.MassFlowRate m_flow_main=1 "Main flow in at port_a";
  parameter SI.Temperature T_main=300 "Main flow temperature";
  parameter SI.MassFlowRate m_flow_inject=0.5 "Injected flow after the ramp";
  parameter SI.Temperature T_inject=350 "Injected water temperature";
  parameter SI.AbsolutePressure p_out=1e5 "Outlet pressure";
  parameter SI.AbsolutePressure p_drawOff=0.8e5 "Pressure behind the draw-off resistance";
  parameter SItf.HydraulicResistance R_drawOff=5e4 "Draw-off resistance";
  final parameter SI.SpecificEnthalpy h_mix=(m_flow_main*Medium.specificEnthalpy_pT(p_out, T_main)
       + m_flow_inject*Medium.specificEnthalpy_pT(p_out, T_inject))/(m_flow_main + m_flow_inject)
    "Flow-weighted mix of main and injected water";
  SI.Mass m=pipe.nParallel*sum(pipe.ms) "Water in the pipe";
  parameter SI.Mass m_0(fixed=false) "Water in the pipe at the start";
  SI.Mass m_net(min=-Modelica.Constants.inf, start=0, fixed=true)
    "Integral of the mass flows into the pipe's ports";
  SI.Energy U=pipe.nParallel*sum(pipe.Us) "Internal energy of the water in the pipe";
  parameter SI.Energy U_0(fixed=false) "Internal energy at the start";
  SI.Energy E_net(start=0, fixed=true)
    "Integral of the enthalpy flows into the pipe's ports and of the work term";
  SItf.NonDim massError=(m_net - (m - m_0))/max(abs(m - m_0), 1e-6)
    "Mass in minus out minus stored, over stored";
  SItf.NonDim energyError=(E_net - (U - U_0))/max(abs(U - U_0), 1)
    "Energy in minus out minus stored, over stored";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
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
    "Horizontal pipe with a side port on volume 2 and one on volume 4"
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
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance(
    redeclare package Medium = Medium,
    R=R_drawOff) "Resistance between volume 4 and the draw-off"
    annotation (Placement(transformation(extent={{30,50},{50,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drawOff(
    redeclare package Medium = Medium,
    p=p_drawOff,
    T=T_main,
    nPorts=1) "Water drawn off volume 4"
    annotation (Placement(transformation(extent={{90,50},{70,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_main,
    nPorts=1) "Pipe outlet"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={pipe.mediums[5].h,pipe.mediums[4].h,massError,energyError},
    x_reference={h_mix,h_mix,0,0})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
initial equation
  m_0 = m;
  U_0 = U;
equation
  der(m_net) = pipe.port_a.m_flow + pipe.port_b.m_flow + sum(pipe.fluidPorts.m_flow);
  der(E_net) = pipe.port_a.m_flow*actualStream(pipe.port_a.h_outflow) + pipe.port_b.m_flow*
    actualStream(pipe.port_b.h_outflow) + sum(pipe.fluidPorts[i].m_flow*actualStream(pipe.fluidPorts[i].h_outflow)
    for i in 1:pipe.nFluidPorts) + pipe.nParallel*sum(pipe.Wb_flows);
  connect(main.ports[1], pipe.port_a)
    annotation (Line(points={{-60,0},{-20,0}}, color={0,127,255}));
  connect(pipe.port_b, outlet.ports[1])
    annotation (Line(points={{20,0},{60,0}}, color={0,127,255}));
  connect(m_flow_injectRamp.y, inject.m_flow_in)
    annotation (Line(points={{-79,60},{-70,60},{-70,68},{-60,68}}, color={0,0,127}));
  connect(inject.ports[1], pipe.fluidPorts[1])
    annotation (Line(points={{-40,60},{8,60},{8,10}}, color={0,127,255}));
  connect(pipe.fluidPorts[2], drawOffResistance.port_a)
    annotation (Line(points={{8,10},{8,40},{20,40},{20,60},{33,60}}, color={0,127,255}));
  connect(drawOffResistance.port_b, drawOff.ports[1])
    annotation (Line(points={{47,60},{70,60}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Tolerance=1e-08), Documentation(info="<html>
<p>A horizontal pipe of five volumes carries 1 kg/s of water at 300 K. From 10 s to 20 s an injection into volume 2 (<code>pipe.fluidPorts[1]</code>) ramps up to 0.5 kg/s of water at 350 K, and volume 4 (<code>pipe.fluidPorts[2]</code>) is drawn off through a linear resistance to a lower pressure. The list <code>iVs = {2,4}</code> gives the pipe these two side ports and no others.</p>
<h4>What to look at</h4>
<p>Downstream of volume 2 the water is the flow-weighted mix of the main and injected flows, so at steady state the specific enthalpies of volume 5 (the outlet) and volume 4 (the draw-off) equal <code>h_mix</code>, which the example computes from the parameters. <code>massError</code> and <code>energyError</code> compare what entered through all ports (and the work term <code>pipe.Wb_flows</code>) with what the pipe stored.</p>
<p>The medium takes pressure and temperature as inputs, so the stored mass and energy are exact functions of the states the solver integrates, and the two errors shrink with the solver tolerance. With <code>Modelica.Media.Water.StandardWater</code> (pressure and enthalpy inputs) they do not: its density uses the approximate backward equation T(p,h), and in this example the stored mass then differs from the integrated flows by about 5e-4 of its change at any tolerance.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Outlet volume specific enthalpy</td><td><code>pipe.mediums[5].h</code></td><td><code>h_mix</code></td></tr>
<tr><td>Draw-off volume specific enthalpy</td><td><code>pipe.mediums[4].h</code></td><td><code>h_mix</code></td></tr>
<tr><td>Mass balance error over the stored change</td><td><code>massError</code></td><td>0</td></tr>
<tr><td>Energy balance error over the stored change</td><td><code>energyError</code></td><td>0</td></tr>
</table>
</html>"));
end InjectAndDrawOff_Test;
