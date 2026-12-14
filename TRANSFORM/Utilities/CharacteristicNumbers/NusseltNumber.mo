within TRANSFORM.Utilities.CharacteristicNumbers;
function NusseltNumber "Nusselt number from the heat transfer coefficient"
  extends Modelica.Icons.Function;
  input SI.CoefficientOfHeatTransfer alpha "Heat transfer coefficient";
  input SI.Length D "Characteristic dimension";
  input SI.ThermalConductivity lambda "Thermal conductivity";
  output SI.NusseltNumber Nu "Nusselt number";
algorithm
  Nu := alpha.*D./lambda;
  annotation (Documentation(info="Nusselt number Nu = alpha*D/lambda"));
end NusseltNumber;
