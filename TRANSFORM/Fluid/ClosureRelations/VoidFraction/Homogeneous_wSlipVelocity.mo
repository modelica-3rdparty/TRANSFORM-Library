within TRANSFORM.Fluid.ClosureRelations.VoidFraction;
model Homogeneous_wSlipVelocity
  "Volume void fraction with velocity slip ratio (i.e., S = 1 is homogeneous model)"
  extends PartialVoidFraction;
equation
  alphaV = rho_p*x_abs/(S*rho_s*(1 - x_abs) + rho_p*x_abs);
  annotation (Documentation(info="<html>
<p>Void fraction from the quality and the slip ratio <code>S</code>, the velocity of the secondary phase (e.g., vapor) over that of the primary phase (e.g., liquid). With <code>S = 1</code> it is the homogeneous model. The function <code>alphaV_Homogeneous_wSlipRatio</code> has the same relation.</p>
<h4>Equations</h4>
<pre>alphaV = rho_p*x_abs/(S*rho_s*(1 - x_abs) + rho_p*x_abs)</pre>
</html>"));
end Homogeneous_wSlipVelocity;
