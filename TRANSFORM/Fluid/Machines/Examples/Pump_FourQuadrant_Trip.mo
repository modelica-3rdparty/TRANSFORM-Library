within TRANSFORM.Fluid.Machines.Examples;
model Pump_FourQuadrant_Trip
  "Pump_FourQuadrant on a shaft: the motor trips, the pump coasts down, the flow reverses and the pump turns backwards"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater "Water";

  parameter SI.MassFlowRate m_flow_nominal=50 "Rated flow";
  parameter SI.Height head_nominal=30 "Rated head";
  parameter SI.AngularVelocity omega_nominal=Modelica.Units.Conversions.from_rpm(1500)
    "Rated speed";
  parameter SI.Efficiency eta_nominal=0.8 "Efficiency at the rated point";
  parameter SI.Temperature T=300 "Water temperature";
  parameter SI.Pressure p_suction=2e5 "Pump suction pressure at the rated point";
  final parameter SI.Density d_suction=Medium.density_pTX(p_suction, T, Medium.X_default)
    "Density at the pump suction";
  final parameter SI.PressureDifference dp_nominal=d_suction*Modelica.Constants.g_n*head_nominal
    "Rated pressure rise";
  parameter SI.PressureDifference dp_static=0.5*dp_nominal
    "Discharge tank above the suction tank (stands for a second pump pushing back)";
  parameter SI.PressureDifference dp_line=0.25*dp_nominal
    "Pressure loss of the suction line at the rated flow";
  parameter SI.MomentOfInertia J=5 "Inertia of motor, shaft and impeller";

  inner TRANSFORM.Fluid.System system(p_start=p_suction, T_start=T)
    annotation (Placement(transformation(extent={{60,60},{80,80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT suctionTank(
    redeclare package Medium = Medium,
    p=p_suction + dp_line,
    T=T,
    nPorts=1) "Suction tank"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance suctionLine(
    redeclare package Medium = Medium, R=dp_line/m_flow_nominal) "Suction line"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(
    redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    omega_nominal=omega_nominal,
    eta_nominal=eta_nominal,
    p_a_start=p_suction,
    T_a_start=T) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance dischargeLine(
    redeclare package Medium = Medium, R=(dp_nominal - dp_static - dp_line)/m_flow_nominal)
    "Discharge line and valve"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT dischargeTank(
    redeclare package Medium = Medium,
    p=p_suction + dp_line + dp_static,
    T=T,
    nPorts=1) "Discharge tank, dp_static above the suction tank"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  Modelica.Mechanics.Rotational.Components.Inertia inertia(
    J=J,
    phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true)) "Motor, shaft and impeller"
    annotation (Placement(transformation(extent={{-20,30},{0,50}})));
  Modelica.Mechanics.Rotational.Sources.Torque motor "Motor torque"
    annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  Modelica.Blocks.Sources.Step trip(
    height=-pump.tau_shaft_nominal,
    offset=pump.tau_shaft_nominal,
    startTime=10) "Rated shaft torque, then 0 (motor trip)"
    annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.omega, pump.m_flow,
        pump.head}) annotation (Placement(transformation(extent={{80,60},{100,80}})));
equation
  connect(suctionTank.ports[1], suctionLine.port_a)
    annotation (Line(points={{-80,0},{-57,0}}, color={0,127,255}));
  connect(suctionLine.port_b, pump.port_a)
    annotation (Line(points={{-43,0},{-10,0}}, color={0,127,255}));
  connect(pump.port_b, dischargeLine.port_a)
    annotation (Line(points={{10,0},{43,0}}, color={0,127,255}));
  connect(dischargeLine.port_b, dischargeTank.ports[1])
    annotation (Line(points={{57,0},{80,0}}, color={0,127,255}));
  connect(trip.y, motor.tau)
    annotation (Line(points={{-69,40},{-52,40}}, color={0,0,127}));
  connect(motor.flange, inertia.flange_a)
    annotation (Line(points={{-30,40},{-20,40}}, color={0,0,0}));
  connect(inertia.flange_b, pump.shaft)
    annotation (Line(points={{0,40},{10,40},{10,20},{0,20},{0,6}}, color={0,0,0}));
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>A pump on a shaft delivers water from a suction tank to a discharge tank that stands higher, as a
second pump pushing back would. At 10 s the motor torque drops to zero. The pump coasts down, the
discharge tank turns the flow around, and the reversed flow drives the pump backwards until it turns
at the speed where the reversed flow gives it no torque. No shaft friction is set, as in the
default.</p>
<p>The pump has only its rated point, so the whole map is the reference set (<code>Radial</code>).</p>
</html>"));
end Pump_FourQuadrant_Trip;
