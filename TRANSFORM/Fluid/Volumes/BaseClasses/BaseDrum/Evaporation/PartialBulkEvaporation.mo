within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation;
partial model PartialBulkEvaporation "Base bubble transport model"
  input SI.QualityFactor x(min=0.0, max=1.0) "Vapor quality in liquid";
  input SI.Mass m "Mass of liquid";
  SI.MassFlowRate m_flow "Mass flow rate of vapor bubbles";
  annotation (Documentation(info="<html>
<p>Base of the models for the bubbles that rise out of the liquid region of a <code>Pressurizer</code>. The vessel gives the steam quality and the mass of the region; an extending model calculates <code>m_flow</code>, positive from the liquid to the vapor.</p>
</html>"));
end PartialBulkEvaporation;
