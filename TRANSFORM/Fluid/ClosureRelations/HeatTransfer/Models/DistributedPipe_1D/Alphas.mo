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
        coordinateSystem(preserveAspectRatio=false)));
end Alphas;
