model FuelPellet "Fuel column of 8.2 mm diameter and 1 m length with 20 kW and its surface at 700 K"
  import TRANSFORM.HeatAndMassTransfer;
  parameter Real R=0.0041 "Radius of the pellet in m";
  HeatAndMassTransfer.DiscretizedModels.Conduction_1D pellet(
    redeclare package Material = TRANSFORM.Media.Solids.UO2,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r (nR=20, r_outer=R, length_z=1),
    redeclare model InternalHeatModel = HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration (q_ppp=20e3/(Modelica.Constants.pi*R^2)),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=700);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature surface(T=700);
equation
  connect(pellet.port_b1, surface.port);
  annotation (experiment(StopTime=100));
end FuelPellet;
