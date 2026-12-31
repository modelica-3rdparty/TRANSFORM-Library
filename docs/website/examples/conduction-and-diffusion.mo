model HydrogenThroughSteel "Hydrogen diffuses through a hot steel wall"
  import TRANSFORM.HeatAndMassTransfer;
  HeatAndMassTransfer.DiscretizedModels.HMTransfer_1D wall(
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D
        (nX=20, length_x=0.002, length_y=1, length_z=1),
    nC=1,
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.ArrheniusEquation
        (iTable={3}),
    exposeState_a1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=873.15);
  HeatAndMassTransfer.BoundaryConditions.Mass.Concentration inside(nC=1, C={1});
  HeatAndMassTransfer.BoundaryConditions.Mass.Concentration outside(nC=1, C={0});
equation
  connect(inside.port, wall.portM_a1);
  connect(wall.portM_b1, outside.port);
  annotation (experiment(StopTime=10000));
end HydrogenThroughSteel;
