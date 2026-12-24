within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation;
model ConstantTimeDelay "Constant time | Vapor mass in the liquid over tau"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.PartialBulkEvaporation;
  input SI.Mass m "Mass of region" annotation(Dialog(group="Inputs"));
  parameter SI.Time tau = 1e6 "Time constant for bubble/droplet transport";
equation
  m_flow = medium2.x_abs*m/tau;
  annotation (Documentation(info="<html>
<p>Bubbles that rise out of a liquid region: its vapor mass leaves within the time constant <code>tau</code>.</p>
<h4>Equations</h4>
<pre>m_flow = x*m/tau</pre>
<p>with the steam quality <code>x</code> and the mass <code>m</code> of the region.</p>
<h4>Use</h4>
<ul>
<li>With the default <code>tau</code> practically nothing passes: set it.</li>
</ul>
</html>"));
end ConstantTimeDelay;
