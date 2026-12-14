within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface;
partial model PartialPhase_m_flow "Base mass transport model at the liquid surface"
  replaceable package Medium =
      Modelica.Media.Interfaces.PartialMedium "Medium in the component"
    annotation(Dialog(tab="Internal Interface",enable=false));
  // Inputs provided model
  input Medium.ThermodynamicState state_liquid "Liquid thermodynamic state";
  input Medium.ThermodynamicState state_vapor "Vapor thermodynamic state";
  Real alphaD(unit="kg/(s.m2.K)") "Mass flow per area and vapor-liquid temperature difference";
end PartialPhase_m_flow;
