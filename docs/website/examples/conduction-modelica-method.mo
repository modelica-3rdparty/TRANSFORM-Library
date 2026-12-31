model HeatedPlate "Heated plate, insulated on one side, with the older class and with its replacement"
  import TRANSFORM.HeatAndMassTransfer;
  import TRANSFORM.HeatAndMassTransfer.DiscretizedModels;
  parameter Integer n=4 "Volumes";
  parameter Modelica.Units.SI.Power Q[n]=fill(500e3/n, n) "Heat in each volume";
  DiscretizedModels.ModelicaMethod.Conduction_1D old(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=n, length_x=0.01),
    T_a1_start=350);
  DiscretizedModels.Conduction_1D new(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=n, length_x=0.01),
    redeclare model InternalHeatModel = DiscretizedModels.BaseClasses.Dimensions_1.GenericHeatGeneration (Q_gens=Q),
    T_a1_start=350);
  Modelica.Blocks.Sources.RealExpression heat[n](y=Q);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature coolant[2](each T=350);
equation
  connect(heat.y, old.Q_gen);
  connect(coolant[1].port, old.port_b1);
  connect(coolant[2].port, new.port_b1);
  annotation (experiment(StopTime=100));
end HeatedPlate;
