within TRANSFORM.Utilities.CharacteristicNumbers;
function HeatTransferCoeffient
  "Heat transfer coefficient from the Nusselt number"
  extends Modelica.Icons.Function;
  input SI.NusseltNumber Nu "Nusselt number";
  input SI.Length D "Characteristic dimension";
  input SI.ThermalConductivity lambda "Thermal conductivity";
  output SI.CoefficientOfHeatTransfer alpha "Heat transfer coefficient";
algorithm
  alpha := Nu*lambda/D;
  annotation (Documentation(info="<html>
<p>Heat transfer coefficient from a Nusselt number: <code>alpha = Nu*lambda/D</code>. <code>D</code> and <code>lambda</code> are those of the correlation that gives <code>Nu</code>, often the hydraulic diameter and the conductivity of the fluid. <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.NusseltNumber\">NusseltNumber</a> is the inverse.</p>
</html>"));
end HeatTransferCoeffient;
