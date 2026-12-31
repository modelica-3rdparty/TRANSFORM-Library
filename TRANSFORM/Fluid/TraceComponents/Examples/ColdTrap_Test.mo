within TRANSFORM.Fluid.TraceComponents.Examples;
model ColdTrap_Test "Helium that cools down loses one trace substance after the other to a cold trap"
  import TRANSFORM;
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Helium.Helium_ph (
      extraPropertiesNames={"xenon","krypton","argon","neon"}) "Helium with four trace substances";
  parameter SI.Temperature T_trap[Medium.nC]={120,90,65,40}
    "Temperature at which half of the change of eta is done";
  parameter SI.TemperatureDifference dT_trap=5
    "The change of eta goes from T_trap + dT_trap to T_trap - dT_trap";
  parameter SItf.NonDim eta_warm[Medium.nC]=fill(0, Medium.nC) "Fraction removed above T_trap";
  parameter SItf.NonDim eta_cold[Medium.nC]={0.99,0.98,0.95,0.9} "Fraction removed below T_trap";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=0.01,
    T=300,
    C={1e-6,2e-6,3e-6,4e-6},
    nPorts=1) annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume cooler(
    redeclare package Medium = Medium,
    p_start=2e5,
    T_start=300,
    C_start=source.C,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    use_HeatPort=true) "Gas in the trap" annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance transfer(R_val=1e-3)
    "Heat transfer to the wall" annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-40,-26})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall(use_port=true)
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-40,-54})));
  Modelica.Blocks.Sources.Ramp T_wall(
    height=-285,
    duration=1000,
    offset=300,
    startTime=100) annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  TRANSFORM.Fluid.TraceComponents.SimpleSeparator trap(redeclare package Medium = Medium,
      eta={Modelica.Fluid.Utilities.regStep(
        cooler.medium.T - T_trap[i],
        eta_warm[i],
        eta_cold[i],
        dT_trap) for i in 1:Medium.nC}) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=2e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume store(
    redeclare package Medium = Medium,
    p_start=2e5,
    T_start=300,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
    mC_gen=trap.mC_flows_sep) "Collects what the trap removes"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x=cat(1, trap.port_b.C_outflow*1e6, {sum(store.mC)*1e6}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], cooler.port_a) annotation (Line(points={{-70,0},{-46,0}}, color={0,127,255}));
  connect(cooler.port_b, trap.port_a) annotation (Line(points={{-34,0},{-10,0}}, color={0,127,255}));
  connect(trap.port_b, resistance.port_a) annotation (Line(points={{10,0},{33,0}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{47,0},{70,0}}, color={0,127,255}));
  connect(wall.port, transfer.port_a) annotation (Line(points={{-40,-44},{-40,-33}}, color={191,0,0}));
  connect(transfer.port_b, cooler.heatPort) annotation (Line(points={{-40,-19},{-40,-6}}, color={191,0,0}));
  connect(T_wall.y, wall.T_ext) annotation (Line(points={{-59,-80},{-40,-80},{-40,-58}}, color={0,0,127}));
  annotation (experiment(StopTime=1200, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Shows how to let the fraction that a separator removes depend on the temperature, separately for each trace substance, and how to use what it removes. The temperatures and fractions are assumed values.</p>
<ul>
<li>The input <code>eta</code> of <code>trap</code> is a smooth step between two values around the trapping temperature of each substance. It may depend on any other variable, such as the pressure, in the same way.</li>
<li><code>mC_flows_sep</code> of <code>trap</code> is the flow of each substance that leaves the gas. Here it goes into the volume <code>store</code>, which keeps the inventory.</li>
</ul>
</html>"));
end ColdTrap_Test;
