within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Condensation;
model ConstantTimeDelay "Constant time | Liquid mass in the vapor over tau"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Condensation.PartialBulkCondensation;
  input SI.Mass m "Mass of region" annotation(Dialog(group="Inputs"));
  parameter SI.Time tau = 1e6 "Time constant for bubble/droplet transport";
equation
  m_flow = (1.0-medium2.x_abs)*m/tau;
  annotation (Documentation(info="<html>
<p>Liquid that falls out of a vapor region: its liquid mass leaves within the time constant <code>tau</code>.</p>
<h4>Equations</h4>
<pre>m_flow = (1 - x)*m/tau</pre>
<p>with the steam quality <code>x</code> and the mass <code>m</code> of the region.</p>
<h4>Use</h4>
<ul>
<li>With the default <code>tau</code> practically nothing passes: set it.</li>
</ul>
</html>"));
end ConstantTimeDelay;
