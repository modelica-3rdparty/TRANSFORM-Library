within TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer;
model ConstantHeatTransferCoefficient "Constant heat transfer coefficient"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.PartialHeatTransfer;
  parameter SI.CoefficientOfHeatTransfer alpha0 = 0 "Heat transfer coefficient";
equation
  alpha = alpha0;
  annotation (Documentation(info="<html>
<p>One heat transfer coefficient between the wall and the liquid or the vapor of a <code>Pressurizer</code>, whatever the state of the fluid. No heat passes until <code>alpha0</code> is set.</p>
</html>"));
end ConstantHeatTransferCoefficient;
