within TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid;
function T_ph "Return temperature from pressure and specific enthalpy"
  extends Modelica.Icons.Function;
  input SpecificEnthalpy h "Specific enthalpy";
  input AbsolutePressure p "Pressure";
  output Temperature T "Temperature";
algorithm
  T := (h - reference_h - (p - reference_p)*((1 - beta_const*reference_T)/
    reference_d))/cp_const + reference_T;
  annotation (Documentation(info="<html>
<p>Temperature of a linear liquid from its specific enthalpy and pressure, the inverse of the enthalpy of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>:</p>
<p><code>T = reference_T + (h - reference_h - (p - reference_p)*(1 - beta_const*reference_T)/reference_d)/cp_const</code></p>
<p>The medium supplies the constants. The first argument is the enthalpy, the second the pressure.</p>
</html>"));
end T_ph;
