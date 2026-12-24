within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCp_h "Specific heat capacity at constant pressure as a straight line in enthalpy"
  input SpecificEnthalpy h "Specific enthalpy";
  output SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp := cp_h_coef[1]*h + cp_h_coef[2];
  annotation (Inline=true, derivative=specificHeatCapacityCp_h_der,
    Documentation(info="<html>
<p>Specific heat capacity at constant pressure in J/(kg.K) as a straight line in the specific enthalpy: <code>cp_h_coef[1]*h + cp_h_coef[2]</code>. The medium supplies the two coefficients <code>cp_h_coef</code>. Without them the value is the constant <code>cp_const</code>.</p>
<p>The medium finds the temperature from the enthalpy with it, as <code>T0 + h/cp</code>. This is the inverse of its enthalpy <code>cp_T*(T - T0)</code> only if both heat capacities are the same number: a medium that sets <code>cp_T_coef</code> must also set <code>cp_h_coef</code> to match.</p>
</html>"));
end specificHeatCapacityCp_h;
