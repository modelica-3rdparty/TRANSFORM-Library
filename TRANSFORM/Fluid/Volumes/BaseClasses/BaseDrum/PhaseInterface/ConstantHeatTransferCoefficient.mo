within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface;
model ConstantHeatTransferCoefficient "Constant heat transfer coefficient"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_alpha;
  parameter SI.CoefficientOfHeatTransfer alpha0 = 0 "Heat transfer coefficient";
equation
  alpha = alpha0;
end ConstantHeatTransferCoefficient;
