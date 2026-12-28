within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions;
function propertyTemperature_der "Derivative of propertyTemperature"
  extends TRANSFORM.Icons.Function;
  input SI.AbsolutePressure p "Pressure";
  input SI.Temperature T "Temperature";
  input Boolean isR134a=false "= true for Modelica.Media.R134a";
  input Real der_p(unit="Pa/s") "Derivative of the pressure";
  input Real der_T(unit="K/s") "Derivative of the temperature";
  output Real der_T_call(unit="K/s") "Derivative of the temperature to use";
algorithm
  der_T_call := noEvent(if isR134a and p <= Modelica.Media.R134a.R134aData.data.PCRIT + 1000 and abs(T - Modelica.Media.R134a.R134a_ph.saturationTemperature(p)) < 1.001 then
    Modelica.Media.R134a.R134a_ph.saturationTemperature_der_p(p, der_p) else der_T);
  annotation (Inline=true, Documentation(info="<html>
<p>That of the temperature, or for R134a within 1 K of saturation that of the saturation temperature. The jumps have no derivative and are left out.</p>
</html>"));
end propertyTemperature_der;
