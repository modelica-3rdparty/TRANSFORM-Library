within TRANSFORM.HeatExchangers.Examples;
model WaterWater_STHX_baffledShell
  "Water-water shell and tube exchanger with baffles, shell side by the Bell-Delaware method"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater "Water on both sides";
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell(
    D_i=0.597,
    D_l=0.59,
    H=0.1345,
    nBaffles=8,
    S=0.25,
    S_E_a=0.315,
    d_o=0.025,
    d_B=0.026,
    s1=0.032,
    s2=0.0277,
    n_T=258,
    n_W=82,
    DB=0.56,
    e1=0.029,
    nes=16,
    n_MR=11,
    n_MRE=15.5,
    n_RW=4.5,
    d_N_a=0.21) "Shell, baffles and tubes, for the heat transfer and flow models of the shell side";
  parameter SI.Length length=shell.S_E_a + (shell.nBaffles - 1)*shell.S + shell.S_E_b "Length between the tube sheets";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_inlet(
    m_flow=30,
    T(displayUnit="degC") = 293.15,
    redeclare package Medium = Medium,
    nPorts=1) "Cold water to the tubes"
    annotation (Placement(transformation(extent={{-51,-6},{-39,6}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_outlet(
    p(displayUnit="bar") = 200000,
    T(displayUnit="degC") = 313.15,
    redeclare package Medium = Medium,
    nPorts=1) "Tube side outlet"
    annotation (Placement(transformation(extent={{51,-5},{41,5}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_inlet(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T(displayUnit="degC") = 353.15,
    nPorts=1) "Hot water to the shell"
    annotation (Placement(transformation(extent={{51,14},{39,26}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_outlet(
    p(displayUnit="bar") = 200000,
    T(displayUnit="degC") = 333.15,
    redeclare package Medium = Medium,
    nPorts=1) "Shell side outlet"
    annotation (Placement(transformation(extent={{-51,15},{-41,25}})));
  Modelica.Blocks.Sources.Ramp m_flow_shell(
    height=8,
    duration=50,
    offset=8,
    startTime=300) "Shell side flow, doubled halfway"
    annotation (Placement(transformation(extent={{84,20},{72,32}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX STHX(
    redeclare package Medium_shell = Medium,
    redeclare package Medium_tube = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
    p_a_start_shell=shell_outlet.p,
    p_b_start_shell=shell_outlet.p,
    T_a_start_shell=shell_inlet.T,
    T_b_start_shell=shell_outlet.T,
    m_flow_a_start_shell=m_flow_shell.offset,
    p_a_start_tube=tube_outlet.p,
    p_b_start_tube=tube_outlet.p,
    T_a_start_tube=tube_inlet.T,
    T_b_start_tube=tube_outlet.T,
    m_flow_a_start_tube=tube_inlet.m_flow,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.ShellAndTubeHX (
        nV=5,
        nR=2,
        D_o_shell=shell.D_i,
        length_shell=length,
        nTubes=shell.n_T,
        length_tube=length,
        th_wall=0.002,
        dimension_tube=shell.d_o - 2*0.002),
    redeclare model FlowModel_shell =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware (
         shell=shell),
    redeclare model HeatTransfer_shell =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaffledShell_BellDelaware (
         shell=shell),
    redeclare model HeatTransfer_tube =
        TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3)) "Heat exchanger with baffles in the shell"
    annotation (Placement(transformation(extent={{-21,-20},{21,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={STHX.shell.heatTransfer.alphas[1, 1],STHX.shell.heatTransfer.alphas[5, 1],
        STHX.port_a_shell.p - STHX.port_b_shell.p,STHX.shell.mediums[5].T,STHX.tube.mediums[5].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(shell_inlet.ports[1], STHX.port_a_shell) annotation (Line(points={{39,20},
          {21,20},{21,9.2}}, color={0,127,255}));
  connect(shell_outlet.ports[1], STHX.port_b_shell) annotation (Line(points={{-41,20},
          {-21,20},{-21,9.2}}, color={0,127,255}));
  connect(tube_inlet.ports[1], STHX.port_a_tube)
    annotation (Line(points={{-39,0},{-21,0}}, color={0,127,255}));
  connect(tube_outlet.ports[1], STHX.port_b_tube)
    annotation (Line(points={{41,0},{21,0}}, color={0,127,255}));
  connect(m_flow_shell.y, shell_inlet.m_flow_in)
    annotation (Line(points={{71.4,26},{62,26},{62,24.8},{51,24.8}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    experiment(
      StopTime=600,
      __Dymola_NumberOfIntervals=600,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Counterflow shell and tube heat exchanger with 8 single-segmental baffles. The dimensions of the shell are entered once, in the record <code>shell</code>, which the geometry, the heat transfer model and the flow model of the shell side share. The heat exchanger has 5 volumes: their number does not depend on the baffles. The shell side flow is doubled during the run.</p>
<h4>What to look at</h4>
<ul>
<li><code>STHX.shell.heatTransfer.alphas</code>: the coefficient falls towards the cold end, where the water is more viscous, and rises with the flow.</li>
<li><code>STHX.shell.flowModel.dps_f</code>: the pressure loss of each flow segment. The one at the outlet covers half a volume.</li>
</ul>
</html>"));
end WaterWater_STHX_baffledShell;
