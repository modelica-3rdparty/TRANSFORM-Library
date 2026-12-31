model HeatedRod "Rod heated inside and cooled at its surface"
  import TRANSFORM.HeatAndMassTransfer;
  HeatAndMassTransfer.DiscretizedModels.Conduction_1D rod(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_1D_r (nR=4, r_outer=0.01, length_z=1),
    redeclare model ConductionModel = HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    redeclare model InternalHeatModel = HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration (q_ppp=5e7),
    exposeState_a1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=300);
  HeatAndMassTransfer.Resistances.Heat.Convection film(surfaceArea=2*Modelica.Constants.pi*0.01*1, alpha=5000);
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature water(T=300);
equation
  connect(rod.port_b1, film.port_a);
  connect(film.port_b, water.port);
  annotation (experiment(StopTime=100));
end HeatedRod;
