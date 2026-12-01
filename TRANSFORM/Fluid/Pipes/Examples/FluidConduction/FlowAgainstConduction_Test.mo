within TRANSFORM.Fluid.Pipes.Examples.FluidConduction;
model FlowAgainstConduction_Test
  "Steady flow towards a held, hot last volume, in both flow directions"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium "Liquid sodium with constant properties";
  final parameter SI.ThermalConductivity k=Medium.lambda_const "Conductivity of the fluid";
  final parameter SI.SpecificHeatCapacity cp=Medium.cp_const "Specific heat capacity of the flow";
  parameter SI.Temperature T_in=500 "Inlet and start temperature";
  parameter SI.Temperature T_hot=600 "Temperature that holds the last volume";
  parameter SI.AbsolutePressure p_out=1e5 "Outlet pressure";
  parameter SI.MassFlowRate m_flow=0.2 "Mass flow rate";
  parameter SI.Length length=0.3 "Length of the pipe";
  parameter SI.Area crossArea=0.3 "Cross-sectional area";
  parameter SI.PressureDifference dp_nominal=10 "Pressure loss at m_flow";
  parameter SI.ThermalResistance R_hold=1e-4 "Resistance between the held volume and its temperature";
  final parameter SItf.NonDim Pe=m_flow*cp/(k*crossArea/(length/6)) "Peclet number of one volume";
  final parameter SI.TemperatureDifference dT_hold=(T_hot - T_in)/(1 + m_flow*cp*R_hold)
    "Temperature of the held volume above T_in: all heat from the resistance leaves with the flow";
  final parameter SI.Temperature Ts[6]={T_in + dT_hold/(1 + Pe)^(6 - i) for i in 1:6}
    "Temperatures of the volumes, in flow direction";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_ab(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=6,
        crossArea=crossArea,
        dimension=0.5,
        length=length),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    use_HeatTransfer=true,
    p_a_start=p_out + dp_nominal,
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Flow from port_a to port_b against the conduction from volume 6"
    annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_ba(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=6,
        crossArea=crossArea,
        dimension=0.5,
        length=length),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear (dp_nominal=dp_nominal, m_flow_nominal=m_flow),
    redeclare model FluidConduction =
        TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction,
    use_HeatTransfer=true,
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p_out,
    p_b_start=p_out + dp_nominal,
    T_a_start=T_in,
    m_flow_a_start=-m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Flow from port_b to port_a against the conduction from volume 1"
    annotation (Placement(transformation(extent={{-20,-70},{20,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_ab(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T_in,
    nPorts=1) "Cool flow in"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_ab(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_in,
    nPorts=1) "Outlet"
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_ab(T=T_hot) "Holds the last volume in flow direction"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_ab(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_ba(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T_in,
    nPorts=1) "Cool flow in"
    annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_ba(
    redeclare package Medium = Medium,
    p=p_out,
    T=T_in,
    nPorts=1) "Outlet"
    annotation (Placement(transformation(extent={{-80,-60},{-60,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_hot_ba(T=T_hot) "Holds the last volume in flow direction"
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance hold_ba(R_val=R_hold)
    "Resistance to the held temperature"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={pipe_ab.mediums[1].T,pipe_ab.mediums[4].T,pipe_ab.mediums[6].T,pipe_ba.mediums[6].T,pipe_ba.mediums[3].T,pipe_ba.mediums[1].T},
    x_reference={Ts[1],Ts[4],Ts[6],Ts[1],Ts[4],Ts[6]})
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
equation
  connect(source_ab.ports[1], pipe_ab.port_a)
    annotation (Line(points={{-60,30},{-20,30}}, color={0,127,255}));
  connect(pipe_ab.port_b, outlet_ab.ports[1])
    annotation (Line(points={{20,30},{60,30}}, color={0,127,255}));
  connect(T_hot_ab.port, hold_ab.port_a)
    annotation (Line(points={{-80,60},{-57,60}}, color={191,0,0}));
  connect(hold_ab.port_b, pipe_ab.heatPorts[6, 1])
    annotation (Line(points={{-43,60},{0,60},{0,40}}, color={191,0,0}));
  connect(source_ba.ports[1], pipe_ba.port_b)
    annotation (Line(points={{60,-50},{20,-50}}, color={0,127,255}));
  connect(pipe_ba.port_a, outlet_ba.ports[1])
    annotation (Line(points={{-20,-50},{-60,-50}}, color={0,127,255}));
  connect(T_hot_ba.port, hold_ba.port_a)
    annotation (Line(points={{-80,-20},{-57,-20}}, color={191,0,0}));
  connect(hold_ba.port_b, pipe_ba.heatPorts[1, 1])
    annotation (Line(points={{-43,-20},{0,-20},{0,-40}}, color={191,0,0}));
  annotation (experiment(StopTime=4000, Tolerance=1e-09), Documentation(info="<html>
<p>A slow flow of cool sodium runs towards the last volume of a pipe, which is held near a higher temperature through a small resistance on its heat port. Heat conducts upstream, against the flow, until the flow carries all of it back. <code>pipe_ab</code> and <code>pipe_ba</code> are the same pipe with the two flow directions.</p>
<h4>What to look at</h4>
<p>Nothing crosses the pipe's ports by conduction, so in the steady state the flow brings back through each face between two volumes what conducts through it upstream: the temperature above the inlet's grows from one volume to the next by the factor <code>1 + Pe</code>, with the Peclet number of one volume <code>Pe = m_flow*cp/(k*crossArea/dz)</code>. All heat from the resistance leaves with the flow, which gives the temperature of the held volume.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Inlet volume, flow from port_a to port_b</td><td><code>pipe_ab.mediums[1].T</code></td><td><code>Ts[1]</code></td></tr>
<tr><td>Fourth volume in flow direction</td><td><code>pipe_ab.mediums[4].T</code></td><td><code>Ts[4]</code></td></tr>
<tr><td>Held volume</td><td><code>pipe_ab.mediums[6].T</code></td><td><code>Ts[6]</code></td></tr>
<tr><td>Inlet volume, flow from port_b to port_a</td><td><code>pipe_ba.mediums[6].T</code></td><td><code>Ts[1]</code></td></tr>
<tr><td>Fourth volume in flow direction</td><td><code>pipe_ba.mediums[3].T</code></td><td><code>Ts[4]</code></td></tr>
<tr><td>Held volume</td><td><code>pipe_ba.mediums[1].T</code></td><td><code>Ts[6]</code></td></tr>
</table>
</html>"));
end FlowAgainstConduction_Test;
