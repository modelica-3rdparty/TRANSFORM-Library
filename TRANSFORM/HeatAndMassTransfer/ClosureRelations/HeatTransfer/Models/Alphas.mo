within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model Alphas "User specified | Heat transfer coefficient alpha"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialSinglePhase;
  input SI.CoefficientOfHeatTransfer alpha0=0 "Coefficient of heat transfer"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alphas0[nHT]=fill(alpha0, nHT)
    "Coefficient of heat transfer per segment, if non-uniform" annotation (Dialog(group="Inputs"));
equation
  alphas = alphas0;
  Nus = alphas.*dimensions./mediums_film.lambda;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)));
end Alphas;
