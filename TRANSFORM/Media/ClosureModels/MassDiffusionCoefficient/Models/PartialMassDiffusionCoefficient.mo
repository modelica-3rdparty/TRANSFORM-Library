within TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models;
partial model PartialMassDiffusionCoefficient "Base model of a mass diffusion coefficient"
  parameter Integer nC = 1 "# of substances" annotation(Dialog(tab="Internal Interface"));
  input SI.Temperature T "Temperature" annotation(Dialog(tab="Internal Interface",group="Inputs"));
  output SI.DiffusionCoefficient D_abs[nC] "Diffusion coefficient of each substance" annotation(Dialog(tab="Internal Interface",group="Outputs",enable=false));
  annotation (defaultComponentName="massDiffusionCoeff",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -102,-100},{102,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/diffusionCoeffient.jpg")}),
                                                     Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the models that give diffusion coefficients. The flux of a substance is <code>-D_abs*dC/dx</code>, from high to low concentration <code>C</code>, by Fick's law. The coefficient is in m2/s and is the same for amounts in mol and in kg.</p>
<p>A model built on it takes the temperature <code>T</code> and sets <code>D_abs</code>, one value for each of the <code>nC</code> substances.</p>
</html>"));
end PartialMassDiffusionCoefficient;
