within TRANSFORM.Utilities.CharacteristicNumbers;
function LewisNumber "Lewis number, thermal over mass diffusivity"
  extends Modelica.Icons.Function;
  input SItf.NonDim Sc "Schmidt number";
  input SI.PrandtlNumber Pr "Prandtl number";
  output SItf.NonDim Le "Lewis number";
algorithm
  Le := Sc./Pr;
  annotation (Documentation(info="<html>
<p>Ratio of thermal diffusivity to mass diffusivity, <code>Le = Sc/Pr</code></p>
</html>"));
end LewisNumber;
