within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCp_T_der "Time derivative of the specific heat capacity at constant pressure"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_cp "Time derivative of the specific heat capacity at constant pressure";
algorithm
  der_cp := cp_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.specificHeatCapacityCp_T\">specificHeatCapacityCp_T</a>: the slope <code>cp_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end specificHeatCapacityCp_T_der;
