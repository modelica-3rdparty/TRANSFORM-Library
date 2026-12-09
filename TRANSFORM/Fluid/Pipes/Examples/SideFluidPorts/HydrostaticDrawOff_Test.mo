within TRANSFORM.Fluid.Pipes.Examples.SideFluidPorts;
model HydrostaticDrawOff_Test
  "Water drawn off volumes 1 and 4 of a vertical pipe by the hydrostatic head above them"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT "Liquid water";
  parameter SI.Temperature T=300 "Water temperature";
  parameter SI.AbsolutePressure p_top=1e5
    "Pressure at the top of the pipe and, after the ramp, behind the draw-off resistances";
  parameter SI.Length length=5 "Pipe length";
  parameter SItf.HydraulicResistance R_drawOff=1e5 "Resistance of each draw-off";
  final parameter SI.Density d=Medium.density_pT(p_top, T) "Water density";
  final parameter SI.MassFlowRate m_flow_1=-d*Modelica.Constants.g_n*length/R_drawOff
    "Flow into volume 1 from its draw-off, whose pressure is that of port_a at the bottom";
  final parameter SI.MassFlowRate m_flow_4=-d*Modelica.Constants.g_n*0.3*length/R_drawOff
    "Flow into volume 4 from its draw-off, whose center is 1.5 of 5 volume heights below the top";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.2,
        length=length,
        angle=Modelica.Constants.pi/2,
        nV=5),
    iVs={1,4},
    p_a_start=p_top + d*Modelica.Constants.g_n*length,
    p_b_start=p_top,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial)
    "Vertical pipe, port_a at the bottom, with a side port on volume 1 and one on volume 4"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T bottom(
    redeclare package Medium = Medium,
    m_flow=0,
    T=T,
    nPorts=1) "Closed bottom end"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top(
    redeclare package Medium = Medium,
    p=p_top,
    T=T,
    nPorts=1) "Water above the pipe"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance_1(
    redeclare package Medium = Medium,
    R=R_drawOff) "Resistance between volume 1 and the draw-off"
    annotation (Placement(transformation(extent={{30,70},{50,90}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance_4(
    redeclare package Medium = Medium,
    R=R_drawOff) "Resistance between volume 4 and the draw-off"
    annotation (Placement(transformation(extent={{30,30},{50,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drawOff(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=T,
    nPorts=2) "Draw-off, at the pressure of the top after the ramp"
    annotation (Placement(transformation(extent={{90,50},{70,70}})));
  Modelica.Blocks.Sources.Ramp p_drawOff(
    offset=p_top + d*Modelica.Constants.g_n*0.3*length,
    height=-d*Modelica.Constants.g_n*0.3*length,
    duration=5,
    startTime=1) "Pressure behind the draw-off resistances: first that of volume 4, then that of the top"
    annotation (Placement(transformation(extent={{30,-60},{50,-40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=2,
    x={pipe.fluidPorts[1].m_flow,pipe.fluidPorts[2].m_flow},
    x_reference={m_flow_1,m_flow_4})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
equation
  connect(p_drawOff.y, drawOff.p_in)
    annotation (Line(points={{51,-50},{98,-50},{98,68},{92,68}}, color={0,0,127}));
  connect(bottom.ports[1], pipe.port_a)
    annotation (Line(points={{-60,0},{-20,0}}, color={0,127,255}));
  connect(pipe.port_b, top.ports[1])
    annotation (Line(points={{20,0},{60,0}}, color={0,127,255}));
  connect(pipe.fluidPorts[1], drawOffResistance_1.port_a)
    annotation (Line(points={{8,9},{8,80},{33,80}}, color={0,127,255}));
  connect(pipe.fluidPorts[2], drawOffResistance_4.port_a)
    annotation (Line(points={{8,11},{8,40},{33,40}}, color={0,127,255}));
  connect(drawOffResistance_1.port_b, drawOff.ports[1])
    annotation (Line(points={{47,80},{60,80},{60,62},{70,62}}, color={0,127,255}));
  connect(drawOffResistance_4.port_b, drawOff.ports[2])
    annotation (Line(points={{47,40},{60,40},{60,58},{70,58}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Tolerance=1e-06), Documentation(info="<html>
<p>A vertical pipe of five 1 m volumes, closed at the bottom and open at the top to water at 1 bar, all at 300 K. The side ports of volumes 1 and 4 (<code>pipe.fluidPorts[1]</code> and <code>pipe.fluidPorts[2]</code>) are joined through equal linear resistances to water whose pressure ramps from that of volume 4 down to that of the top, from 1 s to 6 s. Each side port carries the pressure of its own volume, so at the end each draw-off is driven by the hydrostatic head above that pressure: 1.5 m for volume 4, whose pressure is at its center, and 5 m for volume 1, whose state the pipe exposes at <code>port_a</code> (<code>exposeState_a = true</code>, the default), at the bottom. The pipe is wide, so the friction of the small flow down the pipe is negligible.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Flow into volume 1 through its side port</td><td><code>pipe.fluidPorts[1].m_flow</code></td><td><code>m_flow_1</code></td></tr>
<tr><td>Flow into volume 4 through its side port</td><td><code>pipe.fluidPorts[2].m_flow</code></td><td><code>m_flow_4</code></td></tr>
</table>
</html>"));
end HydrostaticDrawOff_Test;
