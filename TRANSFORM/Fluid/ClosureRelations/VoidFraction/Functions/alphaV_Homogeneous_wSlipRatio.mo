within TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions;
function alphaV_Homogeneous_wSlipRatio
  "Volume void fraction with velocity slip ratio (i.e., S = 1 is homogeneous model)"
  extends Modelica.Icons.Function;
  input SI.QualityFactor x_abs "Absolute mass quality of secondary phase";
  input SI.Density rho_p "Primary phase density (e.g., liquid density)";
  input SI.Density rho_s "Secondary phase density (e.g., vapor density)";
  input SItf.NonDim S = 1 "Velocity slip ratio, secondary over primary phase";
  output SItf.VoidFraction alphaV "Void fraction";
algorithm
  alphaV := rho_p*x_abs/(S*rho_s*(1 - x_abs) + rho_p*x_abs);
  annotation (Documentation(info="<html>
<p>Void fraction from the mass quality <code>x_abs</code> and the slip ratio <code>S</code>, the velocity of the secondary phase (e.g., vapor) over that of the primary phase (e.g., liquid):</p><pre>alphaV = rho_p*x_abs/(S*rho_s*(1 - x_abs) + rho_p*x_abs)</pre>
</html>"));
end alphaV_Homogeneous_wSlipRatio;
