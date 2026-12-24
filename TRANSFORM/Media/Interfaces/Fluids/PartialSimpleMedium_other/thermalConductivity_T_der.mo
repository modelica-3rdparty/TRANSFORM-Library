within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function thermalConductivity_T_der "Time derivative of the thermal conductivity"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_lambda "Time derivative of the thermal conductivity";
algorithm
  der_lambda := lambda_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.thermalConductivity_T\">thermalConductivity_T</a>: the slope <code>lambda_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end thermalConductivity_T_der;
