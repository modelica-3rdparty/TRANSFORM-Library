within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCp_h_der "Time derivative of the specific heat capacity at constant pressure from the enthalpy"
  input SpecificEnthalpy h "Specific enthalpy";
  input Real der_h "Time derivative of the specific enthalpy";
  output Real der_cp "Time derivative of the specific heat capacity at constant pressure from the enthalpy";
algorithm
  der_cp := cp_h_coef[1]*der_h;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.specificHeatCapacityCp_h\">specificHeatCapacityCp_h</a>: the slope <code>cp_h_coef[1]</code> times <code>der_h</code>, the time derivative of the specific enthalpy. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end specificHeatCapacityCp_h_der;
