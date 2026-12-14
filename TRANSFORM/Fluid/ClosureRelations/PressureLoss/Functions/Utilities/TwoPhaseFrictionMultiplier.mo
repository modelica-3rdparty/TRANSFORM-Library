within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Utilities;
function TwoPhaseFrictionMultiplier "Two-phase friction multiplier | Homogeneous model"
  //phi^2_fo: tw-phase fritional multiplier based on signle phase friction for the homogenous model steam-water system
  // Source: Collier and Thome, Convective Boiling and Condensation, 3E, Table 2-1, pg. 46
  input SItf.NonDim x_abs "Absolute quality";
  input SI.DynamicViscosity mu_lsat "Liquid dynamic viscosity";
  input SI.DynamicViscosity mu_vsat "Vapor dynamic viscosity";
  input SI.Density rho_lsat "Liquid density";
  input SI.Density rho_vsat "Vapor density";
  output Real phi2 "Two-phase friction multiplier";
algorithm
  phi2 := (1+x_abs*(rho_lsat*(1/rho_vsat-1/rho_lsat)))*(1+x_abs*((mu_lsat-mu_vsat)/mu_vsat))^(-0.25);
annotation(Inline=true,
    Documentation(info="<html>
<p>Factor between the friction of a two-phase flow and that of the same total mass flow as saturated liquid, from the homogeneous model [Collier1996, Table 2-1]. Multiply friction found with the liquid density and viscosity by it, not friction found with those of the mixture.</p><h4>References</h4><p>[Collier1996] Collier, J. G. and Thome, J. R. <i>Convective Boiling and Condensation</i>, 3rd edition, 1996.</p>
</html>"));
end TwoPhaseFrictionMultiplier;
