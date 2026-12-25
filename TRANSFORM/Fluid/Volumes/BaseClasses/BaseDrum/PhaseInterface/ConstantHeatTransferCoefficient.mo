within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface;
model ConstantHeatTransferCoefficient "Constant heat transfer coefficient"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_alpha;
  parameter SI.CoefficientOfHeatTransfer alpha0 = 0 "Heat transfer coefficient";
equation
  alpha = alpha0;
  annotation (Documentation(info="<html>
<p>One heat transfer coefficient at the liquid surface of a <code>Pressurizer</code>. Heat passes from the vapor to the liquid while the vapor is the warmer one. This heat moves no mass through the surface; for that give the vessel a mass transport coefficient.</p>
<h4>Equations</h4>
<pre>Q_flow = alpha0*A*(T_vapor - T_liquid)</pre>
<p>with the area <code>A</code> of the liquid surface.</p>
</html>"));
end ConstantHeatTransferCoefficient;
