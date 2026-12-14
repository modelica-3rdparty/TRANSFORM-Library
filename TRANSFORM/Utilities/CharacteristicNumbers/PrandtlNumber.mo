within TRANSFORM.Utilities.CharacteristicNumbers;
function PrandtlNumber "Prandtl number, momentum over thermal diffusivity"
  extends Modelica.Icons.Function;
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.SpecificHeatCapacity cp "Specific heat capacity at constant pressure";
  input SI.ThermalConductivity lambda "Thermal conductivity";
  output SI.PrandtlNumber Pr "Prandtl number";
algorithm
  Pr := mu.*cp./lambda;
  annotation (Documentation(info="<html>
<p>Ratio of momentum diffusivity to thermal diffusivity, <code>Pr = mu*cp/lambda</code></p>
</html>"));
end PrandtlNumber;
