within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped;
model Evaporation_PhaseSeparation_Hypothesis "Phase separation | Bubbles at the Stokes velocity"
  extends PartialTwoPhase;
  /*
  Source:
  1. NUREG-CR-4449 pg 30
  */
  input SI.Area Ac "Average cross sectional area" annotation(Dialog(group="Inputs"));
  parameter SI.Length d_e = 0.001 "Equivalent spherical bubble diameter";
  SI.Velocity v_bub=ClosureRelations.MassTransfer.Functions.v_Stokes(
        d_e,
        medium.rho_lsat,
        medium.rho_vsat,
        medium.mu_lsat) "Bubble terminal velocity";
equation
  m_flow = noEvent(
             if medium.h > medium.h_lsat and medium.h < medium.h_vsat then
               v_bub*min(1.9*medium.alphaV, 0.9 + 0.1*medium.alphaV)*medium.rho_vsat*Ac
             else
               0);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Steam that leaves a liquid region as bubbles through its surface <code>Ac</code>, where the void fraction is higher than in the region as a whole [NUREG/CR-4449, p. 30].</p>
<h4>Equations</h4>
<pre>m_flow = v_bub*c*rho_vsat*Ac
c = 1.9*alphaV              for alphaV &lt;= 0.5
c = 0.9 + 0.1*alphaV        for alphaV &gt; 0.5</pre>
<p><code>alphaV</code> is the mean void fraction of the region, <code>c</code> that at the surface. The bubbles rise at the velocity <code>v_bub</code> of Stokes' law, <code>v_Stokes</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Only a boiling region releases steam: the flow is zero for liquid below saturation and for pure steam.</li>
<li>Stokes' law holds for creeping flow, <code>rho_lsat*v_bub*d_e/mu_lsat &lt; 1</code>. The default bubble diameter of 1 mm is outside this range and gives too high a velocity.</li>
<li>The values in <code>c</code> are those of the source for tanks, with a distribution parameter of 0.9.</li>
</ul>
<h4>References</h4>
<p>[NUREG/CR-4449] Smith, O. L. et al. <i>A PWR Hybrid Computer Model for Assessing the Safety Implications of Control Systems</i>. NUREG/CR-4449, ORNL/TM-9868, 1986. https://www.osti.gov/servlets/purl/5832266</p>
</html>"));
end Evaporation_PhaseSeparation_Hypothesis;
