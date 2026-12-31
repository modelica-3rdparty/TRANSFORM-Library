model InsulatedPipe "Pipe of 114 mm diameter at 200 degC with 50 mm of insulation, 1 m long, two products"
  import TRANSFORM.HeatAndMassTransfer;
  model Layer = HeatAndMassTransfer.DiscretizedModels.Conduction_1D (
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r (nR=10, r_inner=0.057, r_outer=0.107, length_z=1),
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=303.15);
  Layer fiber(redeclare package Material = TRANSFORM.Media.Solids.FiberGlassGeneric);
  Layer foam(redeclare package Material = TRANSFORM.Media.Solids.FOAMGLAS);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature pipe(T=473.15);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature outside(T=303.15);
equation
  connect(pipe.port, fiber.port_a1);
  connect(pipe.port, foam.port_a1);
  connect(fiber.port_b1, outside.port);
  connect(foam.port_b1, outside.port);
  annotation (experiment(StopTime=1e6));
end InsulatedPipe;
