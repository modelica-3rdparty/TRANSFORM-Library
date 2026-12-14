within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface;
model ConstantMassTransportCoefficient "Constant mass transport coefficient"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface.PartialPhase_m_flow;
  parameter Real alphaD0(unit="kg/(s.m2.K)") = 0
    "Mass flow per area and vapor-liquid temperature difference";
equation
  m_flow = alphaD0*surfaceArea*(state_vapor.T - state_liquid.T);
end ConstantMassTransportCoefficient;
