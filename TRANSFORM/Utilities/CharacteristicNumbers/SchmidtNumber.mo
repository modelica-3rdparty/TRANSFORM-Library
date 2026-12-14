within TRANSFORM.Utilities.CharacteristicNumbers;
function SchmidtNumber "Schmidt number, momentum over mass diffusivity"
  extends Modelica.Icons.Function;
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.Density d "Density";
  input SI.DiffusionCoefficient D_ab "Diffusion coefficient";
  output SItf.NonDim Sc "Schmidt number";
algorithm
  Sc := mu./(d.*D_ab);
  annotation (Documentation(info="<html>
<p>Ratio of momentum diffusivity to mass diffusivity, <code>Sc = mu/(d*D_ab)</code></p>
</html>"));
end SchmidtNumber;
