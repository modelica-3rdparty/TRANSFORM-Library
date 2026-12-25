within TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models;
model GenericCoefficient "Mass diffusion | User defined"
extends PartialMassDiffusionCoefficient;
  input SI.DiffusionCoefficient D_ab0=Modelica.Constants.eps "Diffusion coefficient"
    annotation (Dialog(group="Inputs"));
  input SI.DiffusionCoefficient D_abs0[nC]=fill(D_ab0,nC) "Diffusion coefficient of each substance"
    annotation (Dialog(group="Inputs"));
equation
  D_abs = D_abs0;
  annotation (defaultComponentName = "massDiffusionCoeff",
Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion coefficients given by the user, in m2/s: <code>D_ab0</code> for all substances, or <code>D_abs0</code> for each. Both are inputs and may change in time, for example with <code>T</code>.</p>
<p>The default is <code>Modelica.Constants.eps</code>, a number that is not zero but so small that nothing diffuses: set a value.</p>
</html>"));
end GenericCoefficient;
