within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.PhaseInterface;
model Interface_MassTransportCoefficient "User specified | Proportional to vapor-liquid temperature difference"
  extends PhaseInterface.PartialPhaseInterface;
  input Real alphaM0(unit="kg/(s.m2.K)")=0
    "Mass flow rate per area and vapor-liquid temperature difference" annotation (Dialog(group="Inputs"));
equation
  m_flow = alphaM0*surfaceArea*(state_vapor.T - state_liquid.T);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Interface_MassTransportCoefficient;
