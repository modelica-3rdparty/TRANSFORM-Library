within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.BaseClasses.SinglePhase;
model Nu_Laminar "Laminar | 4.36"
  extends PartialHeatTransferCorrelation;

equation
  Nu = 4.36;

  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Nusselt number of developed laminar flow in a round tube with a uniform heat flux. At a uniform wall temperature it would be 3.66.</p>
</html>"));
end Nu_Laminar;
