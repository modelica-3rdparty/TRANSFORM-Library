within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_LiquidMetal_GraberRieger "Graber-Rieger | Liquid metal | Flow along rod bundles"
  extends PartialHeatTransferCorrelation;

  input Real PDratio "Ratio of rod pitch to rod diameter" annotation(Dialog(group="Inputs"));

equation
  Nu = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal.Nu_GraberRieger(
    Re, Pr, PDratio);

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Nusselt number of liquid metal that flows along the rods of a bundle, from the function <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal.Nu_GraberRieger\">Nu_GraberRieger</a>. The equation, its range and its source are there.</p>
<h4>Use</h4>
<ul>
<li>Only for liquid metals, with the hydraulic diameter of the channel between the rods as <code>dimension</code> of the pipe.</li>
<li>Choose it below <code>Re_lam</code> and above <code>Re_turb</code>, so that no laminar value of a round pipe is mixed in. Below a Peclet number of 150 it is used outside its range; another correlation is better there.</li>
</ul>
</html>"));
end Nu_LiquidMetal_GraberRieger;
