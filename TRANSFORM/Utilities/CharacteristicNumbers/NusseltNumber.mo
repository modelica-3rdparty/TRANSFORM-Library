within TRANSFORM.Utilities.CharacteristicNumbers;
function NusseltNumber "Nusselt number from the heat transfer coefficient"
  extends Modelica.Icons.Function;
  input SI.CoefficientOfHeatTransfer alpha "Heat transfer coefficient";
  input SI.Length D "Characteristic dimension";
  input SI.ThermalConductivity lambda "Thermal conductivity";
  output SI.NusseltNumber Nu "Nusselt number";
algorithm
  Nu := alpha.*D./lambda;
  annotation (Documentation(info="<html>
<p>Ratio of convective to conductive heat transfer across a fluid layer: <code>Nu = alpha*D/lambda</code>, with the conductivity <code>lambda</code> of the fluid. With the conductivity of the solid the same ratio is the <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.BiotNumber\">Biot number</a>. <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.HeatTransferCoeffient\">HeatTransferCoeffient</a> is the inverse.</p>
</html>"));
end NusseltNumber;
