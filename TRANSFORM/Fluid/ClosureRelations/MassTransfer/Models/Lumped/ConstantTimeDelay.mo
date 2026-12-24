within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped;
model ConstantTimeDelay "Constant time | Liquid mass of the region over tau"
  extends PartialTwoPhase;
  input SI.Mass m "Mass of region" annotation(Dialog(group="Inputs"));
  parameter SI.Time tau = 1e6 "Time constant for bubble/droplet transport";
equation
  m_flow = (1.0-medium.x_abs)*m/tau;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Liquid that falls out of a vapor region: its liquid mass leaves within the time constant <code>tau</code>.</p>
<h4>Equations</h4>
<pre>m_flow = (1 - x)*m/tau</pre>
<p>with the steam quality <code>x</code> and the mass <code>m</code> of the region.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>It is for droplets in vapor. It does not describe bubbles that leave a liquid region, which take the vapor mass <code>x*m</code> with them.</li>
<li>With the default <code>tau</code> practically nothing passes: set it.</li>
</ul>
</html>"));
end ConstantTimeDelay;
