within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface;
model ConstantMassTransportCoefficient "Constant mass transport coefficient"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_m_flow;
  parameter Real alphaD0(unit="kg/(s.m2.K)") = 0
    "Mass flow per area and vapor-liquid temperature difference";
equation
  alphaD = alphaD0;
  annotation (Documentation(info="<html>
<p>Condensation and evaporation at the liquid surface of a <code>Pressurizer</code>, in proportion to the temperature difference between vapor and liquid. Vapor condenses while it is warmer than the liquid, and liquid evaporates while it is warmer than the vapor.</p>
<h4>Equations</h4>
<pre>m_flow = alphaD0*A*(T_vapor - T_liquid)</pre>
<p>from the vapor to the liquid, with the area <code>A</code> of the liquid surface. The mass carries the enthalpy of saturated vapor.</p>
</html>"));
end ConstantMassTransportCoefficient;
