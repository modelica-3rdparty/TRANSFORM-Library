within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
model Alphas "User specified | Heat transfer coefficient alpha"
  extends PartialSinglePhase;
  input SI.CoefficientOfHeatTransfer alpha0=0 "Coefficient of heat transfer"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alphas0[nHT]=fill(alpha0, nHT)
    "Coefficient of heat transfer per segment, if non-uniform" annotation (Dialog(group="Inputs"));
equation
  alphas = alphas0;
  //Nus = alphas.*dimensions./mediums_film.lambda;
  Nus =alphas .* dimensions ./ mediaProps.lambda;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer with a coefficient that you give, one for all or one for each segment. It does not depend on the flow. For more than one wall surface in a segment, use the model of the same name in <code>DistributedPipe_1D_MultiTransferSurface</code>.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alpha0</code> or <code>alphas0</code>: with the default, no heat passes.</li>
<li>The Nusselt number is only reported. It is based on the characteristic dimension of the geometry.</li>
</ul>
</html>"));
end Alphas;
