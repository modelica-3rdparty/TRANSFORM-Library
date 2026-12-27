within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions;
function propertyTemperature_der "Derivative of propertyTemperature: that of the temperature"
  extends TRANSFORM.Icons.Function;
  input SI.AbsolutePressure p "Pressure";
  input SI.Temperature T "Temperature";
  input Real der_p(unit="Pa/s") "Derivative of the pressure";
  input Real der_T(unit="K/s") "Derivative of the temperature";
  output Real der_T_call(unit="K/s") "Derivative of the temperature to use";
algorithm
  der_T_call := der_T;
  annotation (Inline=true, Documentation(info="<html>
<p>The jump of at most 0.05 K has no derivative and is left out.</p>
</html>"));
end propertyTemperature_der;
