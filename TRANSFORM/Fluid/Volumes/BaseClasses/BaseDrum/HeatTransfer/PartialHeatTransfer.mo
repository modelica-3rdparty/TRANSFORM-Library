within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer;
partial model PartialHeatTransfer "Base wall heat transfer coefficient model"
  replaceable package Medium =
      Modelica.Media.Interfaces.PartialMedium "Medium in the component"
    annotation(Dialog(tab="Internal Interface",enable=false));
  // Inputs provided model
  input Medium.ThermodynamicState state "Fluid state at the wall";
  SI.CoefficientOfHeatTransfer alpha "Coefficient of heat transfer";
end PartialHeatTransfer;
