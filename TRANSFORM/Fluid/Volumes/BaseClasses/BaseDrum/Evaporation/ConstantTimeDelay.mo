within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation;
model ConstantTimeDelay "Constant time | Vapor mass in the liquid over tau"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.PartialBulkEvaporation;
  parameter SI.Time tau = 0.0001 "Time constant for bubble transport";
equation
  m_flow = x*m/tau;
  annotation (Documentation(info="<html>
<p>Bubbles that rise out of the liquid region of a <code>Pressurizer</code>: the vapor in the liquid leaves within the time constant <code>tau</code>. While the liquid is saturated or subcooled nothing rises.</p>
<h4>Equations</h4>
<pre>m_flow = x*m/tau</pre>
<p>with the steam quality <code>x</code> and the mass <code>m</code> of the region.</p>
</html>"));
end ConstantTimeDelay;
