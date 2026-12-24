within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D;
model AlphasM "User specified | Mass transfer coefficient alphaM"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialSinglePhase;
  input SItf.CoefficientOfMassTransfer alphaM0[Medium.nC]=fill(0, Medium.nC)
    "Coefficient of mass transfer" annotation (Dialog(group="Inputs"));
  input SItf.CoefficientOfMassTransfer alphasM0[nMT,Medium.nC]=fillArray_1D(
      alphaM0, nMT) "Coefficient of mass transfer per segment, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nMT loop
    alphasM[i, :] = alphasM0[i, :];
    Shs[i, :] =alphasM[i, :] .* dimensions[i] ./diffusionCoeff[i].D_abs;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Transfer of trace substances between fluid and wall with a coefficient that you give, one for each substance or one for each segment and substance. It does not depend on the flow.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alphaM0</code> or <code>alphasM0</code>: with the default, nothing passes.</li>
<li>The Sherwood number is only reported; <code>DiffusionCoeff</code> has no effect on the transfer.</li>
</ul>
</html>"));
end AlphasM;
