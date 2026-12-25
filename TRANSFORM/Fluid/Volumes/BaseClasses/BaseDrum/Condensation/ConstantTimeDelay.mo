within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation;
model ConstantTimeDelay "Constant time | Liquid mass in the vapor over tau"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.PartialBulkCondensation;
  parameter SI.Time tau = 0.0001 "Time constant for droplet transport";
equation
  m_flow = (1 - x)*m/tau;
  annotation (Documentation(info="<html>
<p>Droplets that fall out of the vapor region of a <code>Pressurizer</code>: the liquid in the vapor leaves within the time constant <code>tau</code>. While the vapor is saturated or superheated nothing falls.</p>
<h4>Equations</h4>
<pre>m_flow = (1 - x)*m/tau</pre>
<p>with the steam quality <code>x</code> and the mass <code>m</code> of the region.</p>
</html>"));
end ConstantTimeDelay;
