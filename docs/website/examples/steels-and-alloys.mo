model SteelPlates "Two plates of steel 316, 20 mm thick, between 600 and 200 degC"
  import TRANSFORM.HeatAndMassTransfer;
  package Constant = TRANSFORM.Media.Solids.SS316 "Constant density and heat capacity";
  package Variable = TRANSFORM.Media.Solids.SS316_TRACE "All properties change with temperature";
  model Plate = HeatAndMassTransfer.DiscretizedModels.Conduction_1D (
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=5, length_x=0.02, length_y=0.1, length_z=0.1),
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=473.15);
  Plate plate1(redeclare package Material = Constant);
  Plate plate2(redeclare package Material = Variable);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature hot(T=873.15);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold(T=473.15);
equation
  connect(hot.port, plate1.port_a1);
  connect(hot.port, plate2.port_a1);
  connect(plate1.port_b1, cold.port);
  connect(plate2.port_b1, cold.port);
  annotation (experiment(StopTime=600));
end SteelPlates;
