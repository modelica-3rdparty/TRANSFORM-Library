within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function density_T "Density as a straight line in temperature"
  input Temperature T "Temperature";
  output Density d "Density";
algorithm
  d := d_T_coef[1]*T + d_T_coef[2];
  annotation (Inline=true, derivative=density_T_der,
    Documentation(info="<html>
<p>Density in kg/m3 as a straight line in temperature: <code>d_T_coef[1]*T + d_T_coef[2]</code>. The medium supplies the two coefficients <code>d_T_coef</code>. Without them the value is the constant <code>d_const</code>.</p>
</html>"));
end density_T;
