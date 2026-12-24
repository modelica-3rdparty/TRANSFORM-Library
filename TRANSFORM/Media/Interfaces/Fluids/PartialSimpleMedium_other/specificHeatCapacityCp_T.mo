within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCp_T "Specific heat capacity at constant pressure as a straight line in temperature"
  input Temperature T "Temperature";
  output SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp := cp_T_coef[1]*T + cp_T_coef[2];
  annotation (
    Inline=false,
    LateInline=true,
    derivative=specificHeatCapacityCp_T_der,
    Documentation(info="<html>
<p>Specific heat capacity at constant pressure in J/(kg.K) as a straight line in temperature: <code>cp_T_coef[1]*T + cp_T_coef[2]</code>. The medium supplies the two coefficients <code>cp_T_coef</code>. Without them the value is the constant <code>cp_const</code>.</p>
</html>"));
end specificHeatCapacityCp_T;
