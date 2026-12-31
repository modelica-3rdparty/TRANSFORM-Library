model OwnMaterial "Plate of 10 mm with a material of your own, heated with 100 W for 100 s"
  import TRANSFORM.HeatAndMassTransfer;
  package Brick "Example values, not data of a real material"
    extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
      mediumName="Brick", T_min=273.15, T_max=1500);
    redeclare function extends density
    algorithm
      d := 2000;
    end density;
    redeclare function extends specificHeatCapacityCp
    algorithm
      cp := 800 + 0.2*state.T;
    end specificHeatCapacityCp;
    redeclare function extends specificEnthalpy "Integral of the heat capacity"
    algorithm
      h := h_reference + 800*(state.T - T_reference) + 0.1*(state.T^2 - T_reference^2);
    end specificEnthalpy;
    redeclare function extends thermalConductivity
    algorithm
      lambda := 1 + 1e-3*state.T;
    end thermalConductivity;
  end Brick;
  HeatAndMassTransfer.DiscretizedModels.Conduction_1D plate(
    redeclare package Material = Brick,
    redeclare model Geometry = HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=5, length_x=0.01, length_y=0.1, length_z=0.1),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=300);
  HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heater(use_port=true, Q_flow_ext=if time < 100 then 100 else 0);
equation
  connect(heater.port, plate.port_a1);
  annotation (experiment(StopTime=1000));
end OwnMaterial;
