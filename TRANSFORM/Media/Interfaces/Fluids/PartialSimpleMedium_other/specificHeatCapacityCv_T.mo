within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCv_T "Specific heat capacity at constant volume as a straight line in temperature"
  input Temperature T "Temperature";
  output SpecificHeatCapacity cv "Specific heat capacity";
algorithm
  cv := cv_T_coef[1]*T + cv_T_coef[2];
  annotation (Inline=true, derivative=specificHeatCapacityCv_T_der,
    Documentation(info="<html>
<p>Specific heat capacity at constant volume in J/(kg.K) as a straight line in temperature: <code>cv_T_coef[1]*T + cv_T_coef[2]</code>. The medium supplies the two coefficients <code>cv_T_coef</code>. Without them the value is the constant <code>cv_const</code>.</p>
</html>"));
end specificHeatCapacityCv_T;
