within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.Functions;
function BubbleVelocity "Steam that bubbles carry out of a liquid through its surface"
  extends Modelica.Icons.ObsoleteModel;
  /*
  Source:
  1. NUREG-CR-4449 pg 30
  */
  input SItf.VoidFraction alphaV "Void fraction in liquid region";
  input SI.Density rho_v "Vapor density";
  input SI.Area Ac "Average cross sectional area";
  input SI.Velocity v_bub "Bubble terminal velocity";
  output SI.MassFlowRate m_flow "Mass flow rate";
algorithm
  m_flow :=v_bub*min(1.9*alphaV, 0.9 + 0.1*alphaV)*rho_v*Ac;
  annotation (Documentation(info="<html>
<p>Mass flow rate of the steam that leaves a liquid region as bubbles through its surface [NUREG/CR-4449, p. 30]. The model <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.Evaporation_PhaseSeparation_Hypothesis\">Evaporation_PhaseSeparation_Hypothesis</a> uses the same relation, with the steam properties of a medium.</p>
<h4>Equations</h4>
<pre>m_flow = v_bub*c*rho_v*Ac
c = 1.9*alphaV              for alphaV &lt;= 0.5
c = 0.9 + 0.1*alphaV        for alphaV &gt; 0.5</pre>
<p>with the mean void fraction <code>alphaV</code> of the region and the void fraction <code>c</code> at its surface.</p>
<h4>References</h4>
<p>[NUREG/CR-4449] Smith, O. L. et al. <i>A PWR Hybrid Computer Model for Assessing the Safety Implications of Control Systems</i>. NUREG/CR-4449, ORNL/TM-9868, 1986. https://www.osti.gov/servlets/purl/5832266</p>
</html>"));
end BubbleVelocity;
