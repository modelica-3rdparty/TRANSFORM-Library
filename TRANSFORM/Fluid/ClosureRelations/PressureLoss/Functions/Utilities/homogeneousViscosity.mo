within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Utilities;
function homogeneousViscosity "Viscosity of a two-phase mixture for friction | Homogeneous model"
  extends Modelica.Icons.Function;
  input SItf.NonDim x_abs "Absolute quality";
  input SI.DynamicViscosity mu_lsat "Liquid dynamic viscosity";
  input SI.DynamicViscosity mu_vsat "Vapor dynamic viscosity";
  input SI.DynamicViscosity mu "Dynamic viscosity of the fluid, used outside the two-phase region";
  output SI.DynamicViscosity mu_mix "Dynamic viscosity for friction";
algorithm
  mu_mix := if x_abs > 0 and x_abs < 1 then 1/(x_abs/mu_vsat + (1 - x_abs)/mu_lsat) else mu;
  annotation (Documentation(info="<html>
<p>Viscosity <code>1/(x/mu_v + (1 - x)/mu_l)</code> of the homogeneous model [Collier1996, Chapter 2]. With the density of the mixture, a single-phase friction relation then gives the friction of the two-phase flow, and joins that of the liquid and of the vapor without a step. Do not also multiply by <code>TwoPhaseFrictionMultiplier</code>, which is the same model in terms of all-liquid friction.</p>
<h4>References</h4>
<p>[Collier1996] Collier, J. G. and Thome, J. R. <i>Convective Boiling and Condensation</i>, 3rd edition, 1996.</p>
</html>"));
end homogeneousViscosity;
