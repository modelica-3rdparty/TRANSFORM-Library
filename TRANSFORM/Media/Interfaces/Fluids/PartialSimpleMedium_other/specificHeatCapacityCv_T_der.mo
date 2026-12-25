within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function specificHeatCapacityCv_T_der "Time derivative of the specific heat capacity at constant volume"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_cv "Time derivative of the specific heat capacity at constant volume";
algorithm
  der_cv := cv_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.specificHeatCapacityCv_T\">specificHeatCapacityCv_T</a>: the slope <code>cv_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end specificHeatCapacityCv_T_der;
