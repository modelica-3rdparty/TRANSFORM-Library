within TRANSFORM.HeatExchangers.Examples;
model WaterWater_STHX_twoTubePasses "Water-water shell and tube exchanger with one shell pass and two tube passes, from two pipes"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater "Water on both sides";
  parameter Integer nV=10 "Volumes along the shell; the tubes have twice as many";
  parameter Real nTubes=60 "U-tubes";
  parameter SI.Length length=3 "Length of the shell and of one tube pass";
  parameter SI.Length D_shell=0.35 "Inner diameter of the shell";
  parameter SI.Length d_i=0.016 "Inner diameter of the tubes";
  parameter SI.Length th_wall=0.002 "Wall thickness of the tubes";
  parameter SI.Length d_o=d_i + 2*th_wall "Outer diameter of the tubes";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_inlet(
    redeclare package Medium = Medium,
    m_flow=12,
    T(displayUnit="degC") = 353.15,
    nPorts=1) "Hot water to the shell"
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_outlet(
    redeclare package Medium = Medium,
    p(displayUnit="bar") = 200000,
    T(displayUnit="degC") = 333.15,
    nPorts=1) "Shell side outlet"
    annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_inlet(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T(displayUnit="degC") = 293.15,
    nPorts=1) "Cold water to the tubes"
    annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_outlet(
    redeclare package Medium = Medium,
    p(displayUnit="bar") = 200000,
    T(displayUnit="degC") = 313.15,
    nPorts=1) "Tube side outlet"
    annotation (Placement(transformation(extent={{80,-50},{60,-30}})));
  Modelica.Blocks.Sources.Ramp m_flow_tube(
    height=6,
    duration=50,
    offset=6,
    startTime=300) "Tube side flow, doubled halfway"
    annotation (Placement(transformation(extent={{-114,-42},{-94,-22}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface shell(
    redeclare package Medium = Medium,
    use_HeatTransfer=true,
    p_a_start=shell_outlet.p,
    T_a_start=shell_inlet.T,
    T_b_start=shell_outlet.T,
    m_flow_a_start=shell_inlet.m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=nV,
        nSurfaces=2,
        length=length,
        crossArea=Modelica.Constants.pi/4*(D_shell^2 - 2*nTubes*d_o^2),
        perimeter=Modelica.Constants.pi*(D_shell + 2*nTubes*d_o),
        surfaceArea=fill(nTubes*Modelica.Constants.pi*d_o*length, 2)),
    redeclare model HeatTransfer =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region (
         Nus_turb={{TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
          shell.heatTransfer.Res[i],
          shell.heatTransfer.Prs[i],
          beta=0.3) for j in 1:2} for i in 1:nV}))
    "Shell, with one heat transfer surface for each tube pass"
    annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall tubes(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    use_HeatTransferOuter=true,
    nParallel=nTubes,
    p_a_start=tube_outlet.p,
    T_a_start=tube_inlet.T,
    T_b_start=tube_outlet.T,
    m_flow_a_start=m_flow_tube.offset,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (
        nV=2*nV,
        nR=2,
        dimension=d_i,
        length=2*length,
        th_wall=th_wall),
    redeclare model HeatTransfer =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region)
    "U-tubes with their wall: the first half of the volumes is the first pass"
    annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={shell.mediums[nV].T,tubes.pipe.mediums[nV].T,tubes.pipe.mediums[2*nV].T,
        sum(tubes.heatPorts.Q_flow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:nV loop
    connect(tubes.heatPorts[i], shell.heatPorts[i, 1]) "First pass, along the shell flow";
    connect(tubes.heatPorts[2*nV + 1 - i], shell.heatPorts[i, 2]) "Second pass, against it";
  end for;
  connect(shell_inlet.ports[1], shell.port_a)
    annotation (Line(points={{-60,40},{-20,40}}, color={0,127,255}));
  connect(shell.port_b, shell_outlet.ports[1])
    annotation (Line(points={{20,40},{60,40}}, color={0,127,255}));
  connect(tube_inlet.ports[1], tubes.port_a)
    annotation (Line(points={{-60,-40},{-20,-40}}, color={0,127,255}));
  connect(tubes.port_b, tube_outlet.ports[1])
    annotation (Line(points={{20,-40},{60,-40}}, color={0,127,255}));
  connect(m_flow_tube.y, tube_inlet.m_flow_in)
    annotation (Line(points={{-93,-32},{-80,-32}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-100},{100,100}})),
    experiment(
      StopTime=600,
      __Dymola_NumberOfIntervals=600,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Heat exchanger with one shell pass and two tube passes. <code>GenericDistributed_HX</code> has counter and parallel flow; other arrangements in which each fluid follows one path can be built from two pipes, by connecting the volumes that face each other. Here the shell has one heat transfer surface for each tube pass, and the tubes turn at the far end of the shell.</p>
<h4>What to look at</h4>
<ul>
<li>The two <code>connect</code> statements in the loop: they are the flow arrangement. Change the indices for another one.</li>
<li><code>Nus_turb</code> of the shell: the formula for a fluid that is cooled.</li>
<li><code>tubes.pipe.mediums.T</code>: the water warms along both passes, less in the second one.</li>
</ul>
</html>"));
end WaterWater_STHX_twoTubePasses;
