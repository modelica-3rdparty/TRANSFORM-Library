within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model GenericMassDiffusionCoefficient "Diffusion coefficient set for each substance"
  import TRANSFORM.Math.fillArray_1D;
  extends PartialMassDiffusionCoefficient;
  input SI.DiffusionCoefficient D_ab0[nC] = zeros(nC) "Diffusion coefficient of each substance in every volume" annotation(Dialog(group="Inputs"));
  input SI.DiffusionCoefficient D_abs0[nVs[1],nC] = fillArray_1D(D_ab0,nVs[1]) "Diffusion coefficient in each volume, if not uniform" annotation(Dialog(group="Inputs"));
equation
  for ic in 1:nC loop
  for i in 1:nVs[1] loop
    D_abs[i,ic] = D_abs0[i,ic];
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion coefficients given by the user, in m2/s: <code>D_ab0</code> for each substance, the same in every volume, or <code>D_abs0</code> for each volume and substance. Both are inputs and may change in time. The default is zero: nothing diffuses.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>It can not be chosen as <code>DiffusionCoeff</code> of <code>HMTransfer_1D</code>, which takes the models of <code>TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient</code>: use <code>GenericCoefficient</code> there.</li>
</ul>
</html>"));
end GenericMassDiffusionCoefficient;
