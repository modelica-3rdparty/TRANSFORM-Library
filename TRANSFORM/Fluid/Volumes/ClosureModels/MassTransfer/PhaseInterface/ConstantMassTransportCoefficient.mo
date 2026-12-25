within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface;
model ConstantMassTransportCoefficient "Constant mass transport coefficient"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface.PartialPhase_m_flow;
  parameter Real alphaD0(unit="kg/(s.m2.K)") = 0
    "Mass flow per area and vapor-liquid temperature difference";
equation
  m_flow = alphaD0*surfaceArea*(state_vapor.T - state_liquid.T);
  annotation (Documentation(info="<html>
<p>Condensation or evaporation at the surface between the vapor and the liquid of a volume, in proportion to the temperature difference between them.</p>
<h4>Equations</h4>
<pre>m_flow = alphaD0*surfaceArea*(T_vapor - T_liquid)</pre>
<p><code>m_flow</code> is positive into the liquid.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alphaD0</code>: with the default, no mass passes.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The saturation temperature does not appear: vapor above the temperature of the liquid condenses at any pressure.</li>
</ul>
</html>"));
end ConstantMassTransportCoefficient;
