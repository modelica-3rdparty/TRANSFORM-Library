within TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid;
function T_ps "Return temperature from pressure and specific entropy"
  extends Modelica.Icons.Function;
  input AbsolutePressure p "Pressure";
  input SpecificEntropy s "Specific entropy";
  output Temperature T "Temperature";
algorithm
  T := reference_T*cp_const/(cp_const - s + reference_s + (p - reference_p)*(-
    beta_const/reference_d));
  annotation (Documentation(info="<html>
<p>Temperature of a linear liquid from its pressure and specific entropy, the inverse of the entropy of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>:</p>
<p><code>T = reference_T*cp_const/(cp_const - s + reference_s - (p - reference_p)*beta_const/reference_d)</code></p>
<p>The medium supplies the constants. The entropy of this medium is linear in <code>1/T</code>, not in <code>log(T)</code>: it agrees with a constant heat capacity only near <code>reference_T</code>, and it never reaches <code>reference_s + cp_const</code>, where the temperature would be infinite.</p>
</html>"));
end T_ps;
