within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation;
partial model PartialBulkCondensation "Base droplet transport model"
  input SI.QualityFactor x(min=0.0, max=1.0) "Quality of vapor";
  input SI.Mass m "Mass of vapor";
  SI.MassFlowRate m_flow "Mass flow rate of liquid droplets";
  annotation (Documentation(info="<html>
<p>Base of the models for the droplets that fall out of the vapor region of a <code>Pressurizer</code>. The vessel gives the steam quality and the mass of the region; an extending model calculates <code>m_flow</code>, positive from the vapor to the liquid.</p>
</html>"));
end PartialBulkCondensation;
