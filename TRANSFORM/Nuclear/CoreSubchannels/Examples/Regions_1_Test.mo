within TRANSFORM.Nuclear.CoreSubchannels.Examples;
model Regions_1_Test "Reactor core with fuel only after two reactivity steps"
  extends TRANSFORM.Icons.Example;
  parameter SItf.NonDim rho_start(fixed=false, start=0)
    "Reactivity that holds the core at its nominal power until the control rod moves";
  Modelica.Fluid.Sources.MassFlowSource_T m_boundary(
    nPorts=1,
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    m_flow=8*589,
    T(displayUnit="degC") = 520)
    annotation (Placement(transformation(extent={{-108,-10},{-88,10}})));
  Modelica.Fluid.Sources.Boundary_pT P_boundary(
    nPorts=1,
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    p(displayUnit="Pa") = 15649100,
    T(displayUnit="degC") = 563.15)
    annotation (Placement(transformation(extent={{110,-10},{90,10}})));
  inner Fluid.System    system(energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Regions_1    coreSubchannel(
    nParallel=23496,
    p_a_start=P_boundary.p + 1000,
    T_a_start=m_boundary.T,
    T_b_start=m_boundary.T,
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    redeclare package Material_1 = Media.Solids.UO2,
    p_b_start=P_boundary.p,
    energyDynamics=system.energyDynamics,
    energyDynamics_fuel=system.energyDynamics,
    redeclare model HeatTransfer =
        Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    redeclare model Geometry =
        ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
        crossArea=2.726627/23496,
        perimeter=767.6466/23496,
        length=4.27,
        rs_outer={0.5*0.0095},
        nPins=1),
    rho_input=rho_start + ControlRod_Reactivity.y + Other_Reactivity.y,
    Teffref_fuel=624.087,
    Teffref_coolant=547.25,
    T_start_1=623.15)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Step     ControlRod_Reactivity(
                     height=0.001, startTime=100)
    annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  Modelica.Blocks.Sources.Step     Other_Reactivity(
             height=-0.001, startTime=250)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
initial equation
  coreSubchannel.kinetics.Q_total = coreSubchannel.Q_nominal;
equation
  connect(m_boundary.ports[1], coreSubchannel.port_a)
    annotation (Line(points={{-88,0},{-49,0},{-10,0}}, color={0,127,255}));
  connect(coreSubchannel.port_b, P_boundary.ports[1])
    annotation (Line(points={{10,0},{50,0},{90,0}}, color={0,127,255}));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(StopTime=1000, __Dymola_NumberOfIntervals=1000),
    Documentation(info="<html>
<p>A core with bare fuel pins, cooled by water at its nominal power of 1 MW. At 100 s a control rod adds a reactivity of 0.001, which is taken back at 250 s; the power rises with hardly any feedback, because 1 MW hardly warms the pins, and then falls back slowly.</p>
<p>The temperatures at nominal power give a feedback that is not zero, so a steady start with the rods alone would end at another power, or at zero. The initial equation asks for the nominal power, and <code>rho_start</code> becomes the reactivity that balances the feedback, as boron or other rods would.</p>
</html>"));
end Regions_1_Test;
