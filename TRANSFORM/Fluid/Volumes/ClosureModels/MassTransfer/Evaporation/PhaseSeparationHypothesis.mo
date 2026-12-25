within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation;
model PhaseSeparationHypothesis "Phase separation | Bubble rise at terminal velocity"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.PartialBulkEvaporation;
  /*
  Source:
  1. NUREG-CR-4449 pg 30
  */
  input SI.Area Ac "Average cross sectional area" annotation(Dialog(group="Inputs"));
  parameter SI.Length d_e = 0.001 "Equivalent spherical bubble diameter";
  SI.Velocity v_bub=Functions.v_Stokes(
      d_e,
      medium2.rho_lsat,
      medium2.rho_vsat,
      medium2.mu_lsat) "Bubble terminal velocity";
equation
  m_flow = noEvent(
             if medium2.h > medium2.h_lsat and medium2.h < medium2.h_vsat then
               v_bub*min(1.9*medium2.alphaV, 0.9 + 0.1*medium2.alphaV)*medium2.rho_vsat*Ac
             else
               0);
  annotation (Documentation(info="<html>
<p>Vapor that leaves a boiling liquid region through its surface, as bubbles that rise at their terminal velocity.</p>
<h4>Equations</h4>
<pre>m_flow = v_bub*min(1.9*alphaV, 0.9 + 0.1*alphaV)*rho_vsat*Ac</pre>
<p><code>alphaV</code> is the mean void fraction of the region. The second factor is the void fraction at the surface, which is higher than the mean [NUREG4449, p. 30].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The velocity follows Stokes' law, which holds for very small bubbles only. In water the default <code>d_e</code> of 1 mm is outside its range and gives too high a velocity.</li>
<li>The rate is zero unless the enthalpy of the region is between those of saturated liquid and saturated vapor.</li>
</ul>
<h4>References</h4>
<p>[NUREG4449] Smith, O. L. et al. <i>A PWR Hybrid Computer Model for Assessing the Safety Implications of Control Systems</i>. NUREG/CR-4449, ORNL/TM-9868, 1986.</p>
</html>"));
end PhaseSeparationHypothesis;
