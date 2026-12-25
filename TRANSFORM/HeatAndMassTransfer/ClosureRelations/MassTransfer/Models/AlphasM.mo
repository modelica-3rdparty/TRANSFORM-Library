within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models;
model AlphasM "User specified | Mass transfer coefficient alphaM"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialSinglePhase;
  input SItf.CoefficientOfMassTransfer alphaM0[nC]=fill(0, nC)
    "Coefficient of mass transfer" annotation (Dialog(group="Inputs"));
  input SItf.CoefficientOfMassTransfer alphasM0[nMT,nC]=fillArray_1D(
      alphaM0, nMT) "Coefficient of mass transfer per segment, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nMT loop
    alphasM[i, :] = alphasM0[i, :];
    Shs[i, :] =alphasM[i, :] .* dimensions[i] ./ Ds_ab[i, :];
  end for;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass transfer coefficients given by the user for each substance, in m/s, the same for all segments or one set for each. Choose it where the coefficients are known; the flow does not change them.</p>
<h4>Equations</h4>
<p>The Sherwood number is only reported:</p>
<pre>
Sh = alphaM*dimension/D_ab
</pre>
<h4>Use</h4>
<ul>
<li>Set the diffusion coefficients of the substances in the fluid, <code>Ds_ab</code> [m2/s], in the redeclaration: the medium does not provide them. Here they only affect the reported Sherwood and Schmidt numbers.</li>
</ul>
</html>"));
end AlphasM;
