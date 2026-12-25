within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function dynamicViscosity_T_der "Time derivative of the dynamic viscosity"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_eta "Time derivative of the dynamic viscosity";
algorithm
  der_eta := eta_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.dynamicViscosity_T\">dynamicViscosity_T</a>: the slope <code>eta_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end dynamicViscosity_T_der;
