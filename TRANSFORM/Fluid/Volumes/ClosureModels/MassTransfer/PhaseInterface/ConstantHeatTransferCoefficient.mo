within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface;
model ConstantHeatTransferCoefficient "Constant heat transfer coefficient"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface.PartialPhase_alpha;
  parameter SI.CoefficientOfHeatTransfer alpha0 = 0 "Heat transfer coefficient";
equation
  alpha = alpha0;
  Q_flow = alpha*surfaceArea*(state_vapor.T - state_liquid.T);
  annotation (Documentation(info="<html>
<p>Heat transfer through the surface between the vapor and the liquid of a volume, with a coefficient that you give.</p>
<h4>Equations</h4>
<pre>Q_flow = alpha0*surfaceArea*(T_vapor - T_liquid)</pre>
<p><code>Q_flow</code> is positive into the liquid.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alpha0</code>: with the default, no heat passes.</li>
</ul>
</html>"));
end ConstantHeatTransferCoefficient;
