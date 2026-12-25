within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped;
model Condensation_PhaseSeparation_TerminalVelocity "Phase separation | Droplets at a given terminal velocity"
  extends PartialTwoPhase;
  /*
  Source:
  1. NUREG-CR-4449 pg 28
  */
  input SI.Volume V_fluid "Volume of fluid" annotation(Dialog(group="Inputs"));
  input SI.Length L_c "Height of the region: its volume over its area" annotation(Dialog(group="Inputs"));
  parameter SI.Velocity v_drop = 0.79248 "Terminal velocity of the droplets";
  SI.MassFlowRate m_flow_noDelay = m_flow "Deprecated, removed in 1.5.0: use m_flow";
equation
  m_flow = (1.0 - medium.x_abs)*medium.d*V_fluid*v_drop/L_c;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Liquid that falls out of a steam region: droplets, spread evenly in the volume, fall at the velocity <code>v_drop</code> through a region of the height <code>L_c</code>, its volume over its area.</p>
<h4>Equations</h4>
<pre>m_flow = (1 - x)*d*V_fluid*v_drop/L_c</pre>
<p>with the steam quality <code>x</code> and the density <code>d</code> of the mixture: velocity, area <code>V_fluid/L_c</code>, liquid fraction and density multiplied [NUREG/CR-4449, p. 28].</p>
</html>"));
end Condensation_PhaseSeparation_TerminalVelocity;
