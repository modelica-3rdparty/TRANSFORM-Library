within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.PhaseInterface;
model Interface_GasKineticTheory "Gas kinetic theory | Vapor pressure minus saturation pressure"
  extends PhaseInterface.PartialPhaseInterface;
  parameter Real f = 1.0 "Fraction of molecules striking the liquid surface that enter it";
equation
  m_flow = f*surfaceArea*(Medium.fluidConstants[1].molarMass/(2*pi*Modelica.Constants.R*state_vapor.T))^(0.5)*(state_vapor.p - Medium.saturationPressure(state_liquid.T));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass flow rate through the surface between a vapor and a liquid region, from the difference between the vapor pressure and the saturation pressure at the liquid temperature. A positive flow condenses into the liquid, a negative one evaporates.</p>
<h4>Equations</h4>
<pre>m_flow = f*surfaceArea*sqrt(M/(2*pi*R*T_vapor))*(p_vapor - psat(T_liquid))</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Evaporation uses the same <code>f</code> and the vapor temperature as well.</li>
</ul>
</html>"));
end Interface_GasKineticTheory;
