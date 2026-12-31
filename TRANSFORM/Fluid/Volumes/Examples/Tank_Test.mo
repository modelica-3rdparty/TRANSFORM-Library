within TRANSFORM.Fluid.Volumes.Examples;
model Tank_Test "Tank with round heads that is filled and drains to its raised outlet"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  Tank tank(
    redeclare package Medium = Medium,
    nPorts=3,
    heights={2.5,1,0},
    use_openings=true,
    diameters={0.1,0.1,0.05},
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder_hemisphericalHeads (length=2, r_inner=0.5),
    p_surface=2e5,
    p_start=2e5,
    level_start=0.5,
    T_start=293.15,
    use_outputs=true,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-20,0},{20,40}})));
  BoundaryConditions.MassFlowSource_T inlet(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=333.15,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  Modelica.Blocks.Sources.Pulse hotWater(
    amplitude=5,
    width=50,
    period=600,
    nperiod=1) "Hot water for 300 s" annotation (Placement(transformation(extent={{-100,-22},{-80,-2}})));
  FittingsAndResistances.SpecifiedResistance raisedOutlet(redeclare package Medium = Medium, R=4e4)
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
  FittingsAndResistances.SpecifiedResistance drain(redeclare package Medium = Medium, R=1e6)
    annotation (Placement(transformation(extent={{30,-60},{50,-40}})));
  BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=293.15,
    nPorts=2) annotation (Placement(transformation(extent={{100,-40},{80,-20}})));
  inner TRANSFORM.Fluid.SystemTF systemTF(showColors=true, val_min=293.15, val_max=333.15)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={tank.level_out,tank.T_out,raisedOutlet.port_a.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hotWater.y, inlet.m_flow_in) annotation (Line(points={{-79,-12},{-60,-12}}, color={0,0,127}));
  connect(inlet.ports[1], tank.ports[1]) annotation (Line(points={{-40,-20},{0,-20},{0,0}}, color={0,127,255}));
  connect(tank.ports[2], raisedOutlet.port_a) annotation (Line(points={{0,0},{0,-20},{33,-20}}, color={0,127,255}));
  connect(tank.ports[3], drain.port_a) annotation (Line(points={{0,0},{0,-50},{33,-50}}, color={0,127,255}));
  connect(raisedOutlet.port_b, sink.ports[1]) annotation (Line(points={{47,-20},{64,-20},{64,-30},{80,-30}}, color={0,127,255}));
  connect(drain.port_b, sink.ports[2]) annotation (Line(points={{47,-50},{64,-50},{64,-30},{80,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=1500, Interval=3, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Hot water enters above the level for 300 s. It leaves through an outlet 1 m above the bottom and, much less, through a drain at the bottom. When the level has fallen to the raised outlet, only the drain is left.</p>
<h4>What to look at</h4>
<ul>
<li><code>tank.level</code> and <code>tank.covered[2]</code>, the share of the raised outlet below the level.</li>
<li><code>raisedOutlet.port_a.m_flow</code> goes to zero although the gas still pushes with 1 bar.</li>
</ul>
</html>"));
end Tank_Test;
