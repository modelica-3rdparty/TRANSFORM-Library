within TRANSFORM.HeatExchangers.Examples;
model AirWater_FinnedTubes "Air cooler with finned tubes: water in six passes, air across six rows"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.DryAirNasa;
  package Water = Modelica.Media.Water.StandardWater;
  parameter Integer nRows=6 "Tube rows, each one is a pass of the water";
  parameter Integer nTubes=40 "Tubes in a row";
  parameter SI.Length length=4 "Length of a tube";
  parameter SI.Length D=0.0254 "Outer diameter of the tubes without fins";
  parameter SI.Length th_wall=0.0021 "Thickness of the tube wall";
  parameter SI.Length D_fin=0.0572 "Outer diameter of the fins";
  parameter SI.Length th_fin=0.0004 "Fin thickness";
  parameter SI.Length pitch_fin=0.0023 "Distance between fin centers along the tube";
  parameter SI.Length S_T=0.060 "Tube pitch in a row";
  parameter SI.Length S_L=0.052 "Distance between rows";
  TRANSFORM.HeatExchangers.GenericDistributed_HX cooler(
    redeclare package Medium_shell = Air,
    redeclare package Medium_tube = Water,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
        nV=nRows,
        nR=2,
        nTubes=nTubes,
        dimension_tube=D - 2*th_wall,
        th_wall=th_wall,
        length_tube=nRows*length,
        crossArea_shell=nTubes*S_T*length,
        perimeter_shell=2*(nTubes*S_T + length),
        length_shell=nRows*S_L),
    redeclare model HeatTransfer_shell =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossFinnedTubeBundles_BriggsYoung (
        D=D,
        D_fin=D_fin,
        th_fin=th_fin,
        pitch_fin=pitch_fin,
        S_T=S_T,
        S_L=S_L,
        lambda_fin=200),
    redeclare model HeatTransfer_tube =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3),
    massDynamics={Modelica.Fluid.Types.Dynamics.SteadyStateInitial,Modelica.Fluid.Types.Dynamics.SteadyStateInitial},
    p_a_start_shell=air_out.p,
    T_a_start_shell=air_in.T,
    T_b_start_shell=air_out.T,
    m_flow_a_start_shell=air_in.m_flow,
    p_a_start_tube=water_out.p,
    T_a_start_tube=water_in.T,
    T_b_start_tube=water_out.T,
    m_flow_a_start_tube=water_in.m_flow) "Air on the shell side, water in the tubes" annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T air_in(
    redeclare package Medium = Air,
    use_m_flow_in=true,
    m_flow=35,
    T=293.15,
    nPorts=1) "Air from the fan" annotation (Placement(transformation(extent={{60,10},{40,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(
    redeclare package Medium = Air,
    p=100000,
    T=313.15,
    nPorts=1) "Air to the surroundings" annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_in(
    redeclare package Medium = Water,
    m_flow=10,
    T=333.15,
    nPorts=1) "Hot water" annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out(
    redeclare package Medium = Water,
    p=200000,
    T=313.15,
    nPorts=1) "Cooled water" annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  Modelica.Blocks.Sources.Ramp fan(
    offset=air_in.m_flow,
    height=-15,
    duration=10,
    startTime=100) "Air flow, the fan slows down" annotation (Placement(transformation(extent={{90,18},{70,38}})));
  SI.HeatFlowRate Q_flow=sum(cooler.shell.heatPorts[:, 1].Q_flow) "Heat flow from the water to the air";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Q_flow,cooler.shell.mediums[nRows].T,cooler.tube.mediums[nRows].T,cooler.shell.heatTransfer.finEfficiency[1].eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(fan.y, air_in.m_flow_in) annotation (Line(points={{69,28},{60,28}}, color={0,0,127}));
  connect(air_in.ports[1], cooler.port_a_shell) annotation (Line(points={{40,20},{30,20},{30,9.2},{20,9.2}}, color={0,127,255}));
  connect(cooler.port_b_shell, air_out.ports[1]) annotation (Line(points={{-20,9.2},{-30,9.2},{-30,20},{-40,20}}, color={0,127,255}));
  connect(water_in.ports[1], cooler.port_a_tube) annotation (Line(points={{-40,-20},{-30,-20},{-30,0},{-20,0}}, color={0,127,255}));
  connect(cooler.port_b_tube, water_out.ports[1]) annotation (Line(points={{20,0},{30,0},{30,-20},{40,-20}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>An air cooler with round aluminum fins on steel tubes. The water flows through the six rows one after the other, against the air. After 100 s the fan slows down. Every volume is one row. This gives somewhat too little heat: more volumes come closer to the air that crosses the rows.</p>
<ul>
<li>The cross section of the shell side is the full front of the cooler, with nothing taken off for the tubes.</li>
<li>The surface area of the shell side is left at its default, the outside of the tubes without fins. The heat transfer model adds the fins.</li>
<li>The pressure loss of the air across the bundle is not calculated.</li>
</ul>
</html>"));
end AirWater_FinnedTubes;
