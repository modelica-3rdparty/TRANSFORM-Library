within TRANSFORM.Utilities.CharacteristicNumbers;
function SherwoodNumber "Sherwood number from the mass transfer coefficient"
  extends Modelica.Icons.Function;
  input SItf.CoefficientOfMassTransfer alphaM "Mass transfer coefficient";
  input SI.Length D "Characteristic dimension";
  input SI.DiffusionCoefficient D_ab "Mass diffusion coefficient";
  output SItf.NonDim Sh "Sherwood number";
algorithm
  Sh := alphaM.*D./D_ab;
  annotation (Documentation(info="<html>
<p>Dimensionless mass transfer coefficient, <code>Sh = alphaM*D/D_ab</code></p>
</html>"));
end SherwoodNumber;
