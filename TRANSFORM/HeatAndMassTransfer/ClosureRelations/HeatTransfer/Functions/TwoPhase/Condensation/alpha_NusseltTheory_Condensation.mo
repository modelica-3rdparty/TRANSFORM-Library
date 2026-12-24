within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation;
function alpha_NusseltTheory_Condensation
  "Nusselt theory | Film condensation | Vertical plate"
  //Constants
  input SI.Length L_c "Height of the plate";
  // Variables
  input SI.ThermalConductivity lambda "Liquid thermal conductivity that turns Nu into alpha";
  input SI.Density rho_fsat "Saturated liquid density";
  input SI.DynamicViscosity mu_fsat "Liquid dynamic viscosity";
  input SI.ThermalConductivity lambda_fsat "Liquid thermal conductivity";
  input SI.SpecificHeatCapacity cp_fsat
    "Liquid constant pressure heat capacity";
  input SI.Density rho_gsat "Vapor density";
  input SI.DynamicViscosity mu_gsat "Vapor dynamic viscosity";
  input SI.SpecificEnthalpy h_fg "Latent heat of vaporization";
  input SI.Temperature T_state "Fluid state temperature, not used";
  input SI.Temperature T_sat "Fluid saturation temperature";
  input SI.Temperature T_wall "Wall temperature";
  output SI.CoefficientOfHeatTransfer alpha
    "Average coefficient of heat transfer of the plate";
  output SI.NusseltNumber Nu "Average Nusselt number of the plate";
  output SI.SpecificEnthalpy h_fgp "Modified latent heat of vaporization";
  output SItf.NonDim Ja "Jakob number";
algorithm
  Ja :=Utilities.CharacteristicNumbers.JakobNumber(
    cp_fsat,
    T_wall,
    T_sat,
    h_fg);
  h_fgp :=h_fg*(1 + 0.68*Ja);
  Nu := 0.943*(rho_fsat*Modelica.Constants.g_n*(rho_fsat - rho_gsat)*h_fgp*L_c^3/(
          mu_fsat*lambda_fsat*max(T_sat - T_wall,0.001)))^(0.25);
  alpha :=Nu*lambda/L_c;
  annotation (Documentation(info="<html>
<p>Heat transfer coefficient of a laminar liquid film that condenses on a vertical plate, as the average over the height <code>L_c</code>, from Nusselt theory [Incropera2007]. The coefficient belongs to the temperature difference <code>T_sat - T_wall</code>, also for superheated vapor: the heat flux is <code>alpha*(T_sat - T_wall)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Not for a horizontal tube, which uses the diameter and a factor of 0.728 in place of 0.943 [Lienhard2024, Eq. 8.67].</li>
<li>The liquid properties belong to the film: take them at the mean of <code>T_sat</code> and <code>T_wall</code> [Lienhard2024, Sec. 8.5].</li>
<li>It does not switch off: with a wall at <code>T_sat</code> or warmer, the temperature difference is held at 0.001 K and the coefficient is at its highest. Use another coefficient there.</li>
</ul>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
</html>"));
end alpha_NusseltTheory_Condensation;
