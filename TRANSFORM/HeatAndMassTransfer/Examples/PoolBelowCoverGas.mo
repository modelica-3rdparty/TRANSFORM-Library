within TRANSFORM.HeatAndMassTransfer.Examples;
model PoolBelowCoverGas "Hot sodium pool below argon and a double roof, cooled by free convection and radiation"
  extends TRANSFORM.Icons.Example;
  package Sodium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM.Types.FreeConvectionSurface;
  parameter SI.Diameter D=4 "Inner diameter of the vessel";
  parameter SI.Length height_pool=3 "Depth of the pool at the start";
  parameter SI.Length height_gas=1.5 "Height of the gas space at the start";
  parameter SI.Area area=0.25*pi*D^2 "Area of the pool and of the roof";
  parameter SI.Area area_wall=pi*D*height_gas "Vessel wall beside the gas";
  parameter SI.Emissivity epsilon=0.1 "Effective emissivity between a clean pool and steel, and between two steel plates";
  Fluid.Volumes.ExpansionTank pool(
    redeclare package Medium = Sodium,
    A=area,
    level_start=height_pool,
    p_surface=gas.medium.p,
    p_start=1.1e5,
    T_start=773.15,
    use_HeatPort=true,
    Q_gen=heater.y,
    massDynamics=Dynamics.FixedInitial) "Mixed sodium pool with the gas on its surface"
    annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  Fluid.Volumes.SimpleVolume gas(
    redeclare package Medium = Argon,
    redeclare model Geometry = Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=area*(height_pool + height_gas - pool.level)),
    use_HeatPort=true,
    p_start=1.1e5,
    T_start=673.15,
    energyDynamics=Dynamics.FixedInitial) "Closed gas space: its pressure follows its temperature and the level of the pool"
    annotation (Placement(transformation(extent={{10,-10},{-10,10}}, rotation=90, origin={0,-20})));
  Resistances.Heat.ConvectionMedia poolToGas(
    redeclare package Medium = Argon,
    states={gas.medium.state},
    dimensions={D/4},
    surfaceAreas={area},
    redeclare model HeatTransferCoeff = ClosureRelations.HeatTransfer.Models.FreeConvection (surface=FreeConvectionSurface.HorizontalFacingUp))
    "Surface of the pool: a horizontal surface has area over perimeter as dimension"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={0,-54})));
  Resistances.Heat.ConvectionMedia roofToGas(
    redeclare package Medium = Argon,
    states={gas.medium.state},
    dimensions={D/4},
    surfaceAreas={area},
    redeclare model HeatTransferCoeff = ClosureRelations.HeatTransfer.Models.FreeConvection (surface=FreeConvectionSurface.HorizontalFacingDown))
    "Lower side of the roof"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=270, origin={0,12})));
  Resistances.Heat.ConvectionMedia wallToGas(
    redeclare package Medium = Argon,
    states={gas.medium.state},
    dimensions={height_gas},
    surfaceAreas={area_wall},
    redeclare model HeatTransferCoeff = ClosureRelations.HeatTransfer.Models.FreeConvection (surface=FreeConvectionSurface.Vertical))
    "Vessel wall beside the gas"
    annotation (Placement(transformation(extent={{10,-10},{-10,10}}, rotation=180, origin={-34,-20})));
  Resistances.Heat.Radiation poolToRoof(surfaceArea=area, epsilon=epsilon) "Radiation through the gas"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={40,-20})));
  Volumes.SimpleWall roof_lower(
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    th=0.02,
    surfaceArea=area,
    T_start=573.15,
    energyDynamics=Dynamics.FixedInitial) "Lower plate of the roof"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={0,40})));
  Resistances.Heat.GasLayer roofGap(
    redeclare package Medium = Argon,
    isHorizontal=true,
    L=0.1,
    surfaceArea=area) "Argon between the plates of the roof"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={0,64})));
  Resistances.Heat.Radiation roofRadiation(surfaceArea=area, epsilon=epsilon) "Radiation between the plates"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={40,64})));
  BoundaryConditions.Heat.Temperature roof_upper(T=333.15) "Upper plate, cooled"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=270, origin={0,90})));
  BoundaryConditions.Heat.Temperature wall(T=573.15) "Vessel wall"
    annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  Modelica.Blocks.Sources.Step heater(
    height=-6e4,
    offset=8e4,
    startTime=2e5) "Heater in the pool"
    annotation (Placement(transformation(extent={{-60,-100},{-40,-80}})));
  Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pool.heatPort.T,gas.medium.T,gas.medium.p,roof_lower.material.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(pool.heatPort, poolToGas.port_a[1]) annotation (Line(points={{0,-98.4},{0,-61}}, color={191,0,0}));
  connect(poolToGas.port_b[1], gas.heatPort) annotation (Line(points={{0,-47},{0,-20},{6,-20}}, color={191,0,0}));
  connect(wall.port, wallToGas.port_a[1]) annotation (Line(points={{-60,-20},{-41,-20}}, color={191,0,0}));
  connect(wallToGas.port_b[1], gas.heatPort) annotation (Line(points={{-27,-20},{6,-20}}, color={191,0,0}));
  connect(roofToGas.port_b[1], gas.heatPort) annotation (Line(points={{0,5},{0,-20},{6,-20}}, color={191,0,0}));
  connect(roof_lower.port_a, roofToGas.port_a[1]) annotation (Line(points={{0,30},{0,19}}, color={191,0,0}));
  connect(pool.heatPort, poolToRoof.port_a) annotation (Line(points={{0,-98.4},{0,-70},{40,-70},{40,-27}}, color={191,0,0}));
  connect(poolToRoof.port_b, roof_lower.port_a) annotation (Line(points={{40,-13},{40,26},{0,26},{0,30}}, color={191,0,0}));
  connect(roof_lower.port_b, roofGap.port_a) annotation (Line(points={{0,50},{0,57}}, color={191,0,0}));
  connect(roofGap.port_b, roof_upper.port) annotation (Line(points={{0,71},{0,80}}, color={191,0,0}));
  connect(roof_lower.port_b, roofRadiation.port_a) annotation (Line(points={{0,50},{0,52},{40,52},{40,57}}, color={191,0,0}));
  connect(roofRadiation.port_b, roof_upper.port) annotation (Line(points={{40,71},{40,76},{0,76},{0,80}}, color={191,0,0}));
  annotation (
    experiment(StopTime=1e6, Interval=2000, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>A closed vessel with a heated sodium pool, argon above it and a roof of two steel plates with argon between them. The pool gives heat to the gas by free convection and to the roof by radiation. The gas is one volume of fixed mass: its pressure rises when it warms and when the pool expands.</p>
<ul>
<li>Each surface of the gas space has its own <code>ConvectionMedia</code> with <code>FreeConvection</code>. All take the state of the gas from its volume.</li>
<li>The gap in the roof is a <code>GasLayer</code> beside a <code>Radiation</code>.</li>
<li>After 2e5 s the heater falls from 80 to 20 kW.</li>
</ul>
</html>"));
end PoolBelowCoverGas;
