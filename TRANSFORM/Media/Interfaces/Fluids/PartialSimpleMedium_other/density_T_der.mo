within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function density_T_der "Time derivative of the density"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_d "Time derivative of the density";
algorithm
  der_d := d_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.density_T\">density_T</a>: the slope <code>d_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end density_T_der;
