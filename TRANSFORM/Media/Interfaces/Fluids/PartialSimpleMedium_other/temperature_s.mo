within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function temperature_s "Temperature from specific entropy"
  extends Modelica.Icons.Function;
  input SpecificEntropy s "Specific entropy";
  output Temperature T "Temperature";
protected
  Real y "Logarithm of T/T0";
algorithm
  // Newton iteration on specificEntropy, which is an increasing function of y
  y := s/(cp_T_coef[1]*T0 + cp_T_coef[2]);
  for i in 1:10 loop
    y := y - (cp_T_coef[1]*T0*(Modelica.Math.exp(y) - 1) + cp_T_coef[2]*y - s)/(
      cp_T_coef[1]*T0*Modelica.Math.exp(y) + cp_T_coef[2]);
  end for;
  T := T0*Modelica.Math.exp(y);
  annotation (derivative=temperature_s_der, Documentation(info="<html>
<p>Temperature at which the medium has the specific entropy <code>s</code>, the inverse of its entropy</p>
<p><code>s = cp_T_coef[1]*(T - T0) + cp_T_coef[2]*log(T/T0)</code>,</p>
<p>which is the integral of <code>cp/T</code> from <code>T0</code>. It is found by iteration; with a constant heat capacity the first step is exact. The pressure has no effect.</p>
</html>"));
end temperature_s;
