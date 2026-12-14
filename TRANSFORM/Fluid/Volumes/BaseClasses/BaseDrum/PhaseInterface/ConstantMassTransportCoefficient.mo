within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface;
model ConstantMassTransportCoefficient "Constant mass transport coefficient"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_m_flow;
  parameter Real alphaD0(unit="kg/(s.m2.K)") = 0
    "Mass flow per area and vapor-liquid temperature difference";
equation
  alphaD = alphaD0;
end ConstantMassTransportCoefficient;
