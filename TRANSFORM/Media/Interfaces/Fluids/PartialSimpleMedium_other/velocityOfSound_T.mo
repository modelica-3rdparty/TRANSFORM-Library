within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function velocityOfSound_T "Velocity of sound as a straight line in temperature"
  input Temperature T "Temperature";
  output VelocityOfSound a "Velocity of sound";
algorithm
  a := a_T_coef[1]*T + a_T_coef[2];
  annotation (Inline=true, derivative=velocityOfSound_T_der,
    Documentation(info="<html>
<p>Velocity of sound in m/s as a straight line in temperature: <code>a_T_coef[1]*T + a_T_coef[2]</code>. The medium supplies the two coefficients <code>a_T_coef</code>. Without them the value is the constant <code>a_const</code>.</p>
</html>"));
end velocityOfSound_T;
