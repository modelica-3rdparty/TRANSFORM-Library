within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.PhaseInterface;
model Interface_MassTransportCoefficient "User specified | Proportional to vapor-liquid temperature difference"
  extends PhaseInterface.PartialPhaseInterface;
  input Real alphaM0(unit="kg/(s.m2.K)")=0
    "Mass flow rate per area and vapor-liquid temperature difference" annotation (Dialog(group="Inputs"));
equation
  m_flow = alphaM0*surfaceArea*(state_vapor.T - state_liquid.T);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass flow rate through the surface between a vapor and a liquid region, proportional to their temperature difference. A positive flow condenses into the liquid, a negative one evaporates.</p>
<h4>Equations</h4>
<pre>m_flow = alphaM0*surfaceArea*(T_vapor - T_liquid)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The saturation temperature plays no part: the flow stops when both regions have the same temperature.</li>
<li><code>alphaM0</code> is a mass flow rate per area and kelvin, not a mass transfer coefficient in m/s. With the default, nothing passes.</li>
</ul>
</html>"));
end Interface_MassTransportCoefficient;
