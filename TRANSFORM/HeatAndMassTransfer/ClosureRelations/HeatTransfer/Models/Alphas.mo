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
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer coefficient given by the user, one for all segments or one for each. Choose it where the coefficient is known; the flow does not change it.</p>
<h4>Equations</h4>
<p>The Nusselt number is only reported, with the conductivity <code>lambda</code> of the fluid at the film temperature:</p>
<pre>
Nu = alpha*dimension/lambda
</pre>
</html>"));
end Alphas;
