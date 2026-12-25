within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function velocityOfSound_T_der "Time derivative of the velocity of sound"
  input Temperature T "Temperature";
  input Real der_T "Time derivative of the temperature";
  output Real der_a "Time derivative of the velocity of sound";
algorithm
  der_a := a_T_coef[1]*der_T;
  annotation (Inline=true,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.velocityOfSound_T\">velocityOfSound_T</a>: the slope <code>a_T_coef[1]</code> times <code>der_T</code>, the time derivative of the temperature. A tool uses it when it differentiates the property; a model does not call it.</p>
</html>"));
end velocityOfSound_T_der;
