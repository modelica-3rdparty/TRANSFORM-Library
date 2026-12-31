model HeatAroundRing "Tube heated on one side and cooled on the other"
  import TRANSFORM.HeatAndMassTransfer;
  HeatAndMassTransfer.DiscretizedModels.Conduction_1D tube(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_theta
        (nTheta=12, r_inner=0.020, r_outer=0.024, length_z=1),
    T_a1_start=300);
  HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heater(Q_flow=100);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cooler(T=300);
equation
  connect(tube.port_a1, tube.port_b1) "Closes the ring";
  connect(heater.port, tube.port_external[1]);
  connect(cooler.port, tube.port_external[7]);
  annotation (experiment(StopTime=4000));
end HeatAroundRing;
