within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCp_h "Specific heat capacity at constant pressure as a straight line in enthalpy"
  input SpecificEnthalpy h "Specific enthalpy";
  output SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp := cp_h_coef[1]*h + cp_h_coef[2];
  annotation (Inline=true, derivative=specificHeatCapacityCp_h_der,
    Documentation(info="<html>
<p>Specific heat capacity at constant pressure in J/(kg.K) as a straight line in the specific enthalpy: <code>cp_h_coef[1]*h + cp_h_coef[2]</code>.</p>
<p>By default <code>cp_h_coef</code> is the tangent at <code>T0</code> to the heat capacity that <code>cp_T_coef</code> gives, so it is exact for a constant heat capacity and an approximation otherwise. The medium does not use it: it finds the temperature from the enthalpy with <code>cp_T_coef</code> alone.</p>
</html>"));
end specificHeatCapacityCp_h;
