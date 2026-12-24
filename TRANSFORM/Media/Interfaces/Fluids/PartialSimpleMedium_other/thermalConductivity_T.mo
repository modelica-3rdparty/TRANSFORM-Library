within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function thermalConductivity_T "Thermal conductivity as a straight line in temperature"
  input Temperature T "Temperature";
  output ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda := lambda_T_coef[1]*T + lambda_T_coef[2];
  annotation (Inline=true, derivative=thermalConductivity_T_der,
    Documentation(info="<html>
<p>Thermal conductivity in W/(m.K) as a straight line in temperature: <code>lambda_T_coef[1]*T + lambda_T_coef[2]</code>. The medium supplies the two coefficients <code>lambda_T_coef</code>. Without them the value is the constant <code>lambda_const</code>.</p>
</html>"));
end thermalConductivity_T;
