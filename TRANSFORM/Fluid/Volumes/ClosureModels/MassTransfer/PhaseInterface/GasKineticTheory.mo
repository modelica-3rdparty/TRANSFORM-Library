within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface;
model GasKineticTheory "Gas kinetic theory | Vapor minus saturation pressure"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface.PartialPhase_m_flow;
  parameter Real f = 1.0 "Fraction of striking vapor molecules that enter the liquid";
equation
  m_flow = f*surfaceArea*(Medium.fluidConstants[1].molarMass/(2*pi*Modelica.Constants.R*state_vapor.T))^(0.5)*(state_vapor.p - Medium.saturationPressure(state_liquid.T));
  annotation (Documentation(info="<html>
<p>Condensation or evaporation at the surface between the vapor and the liquid of a volume, from the rate at which vapor molecules strike a surface.</p>
<h4>Equations</h4>
<pre>m_flow = f*surfaceArea*sqrt(M/(2*pi*R*T_vapor))*(p_vapor - p_sat(T_liquid))</pre>
<p><code>m_flow</code> is positive into the liquid. It turns where the liquid reaches the saturation temperature of the vapor.</p>
<h4>Use</h4>
<ul>
<li><code>f</code> is the fraction of the striking molecules that enter the liquid. The default 1 gives the largest possible rate.</li>
</ul>
</html>"));
end GasKineticTheory;
