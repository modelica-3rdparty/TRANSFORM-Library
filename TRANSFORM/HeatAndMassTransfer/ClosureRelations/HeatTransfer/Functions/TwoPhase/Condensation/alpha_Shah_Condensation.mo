within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation;
function alpha_Shah_Condensation "Shah | Film condensation | Flow in a tube"
  input SI.Length D "Inner diameter";
  input SItf.MassFlux G "Mass flux of the whole flow";
  input SItf.NonDim x "Steam quality";
  input Real p_reduced "Pressure over critical pressure";
  input SI.DynamicViscosity mu_fsat "Saturated liquid dynamic viscosity";
  input SI.ThermalConductivity lambda_fsat "Saturated liquid thermal conductivity";
  input SI.SpecificHeatCapacity cp_fsat "Saturated liquid constant pressure heat capacity";
  output SI.CoefficientOfHeatTransfer alpha "Coefficient of heat transfer, for T_sat - T_wall";
protected
  SItf.NonDim x_lim "Quality without the steep ends of the powers at 0 and 1";
  SI.CoefficientOfHeatTransfer alpha_lo "Coefficient of the whole flow as liquid";
algorithm
  x_lim := min(0.99, max(1e-4, x));
  alpha_lo := lambda_fsat/D*TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
    Re=abs(G)*D/mu_fsat,
    Pr=cp_fsat*mu_fsat/lambda_fsat);
  alpha := alpha_lo*((1 - x_lim)^0.8 + 3.8*x_lim^0.76*(1 - x_lim)^0.04/min(1, max(1e-4, p_reduced))^0.38);
  annotation (Documentation(info="<html>
<p>Local heat transfer coefficient of a pure vapor that condenses on the wall of a tube while it flows [Shah1979]. It belongs to the difference of saturation and wall temperature, also for superheated vapor. At a quality of 0 it is the coefficient of the liquid (Dittus-Boelter).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Shah's data: water, refrigerants and organic fluids in tubes of 7 to 40 mm, 0.002 to 0.44 of the critical pressure (water: up to about 97 bar), saturation temperatures of 21 to 310 &deg;C and vapor at 3 to 300 m/s. There is no message outside this range.</li>
<li>For pure vapor. Another gas in it, such as air, lowers the coefficient strongly.</li>
<li>The vapor has to drive the film: the coefficient goes to 0 with the flow, where a real film still runs down by gravity.</li>
<li>It is uncertain at the end of condensation, below a quality of about 0.1.</li>
<li>The quality acts from 0.0001 to 0.99, because the formula has infinite slopes at 0 and 1.</li>
</ul>
<h4>References</h4>
<p>[Shah1979] Shah, M. M. A general correlation for heat transfer during film condensation inside pipes. <i>International Journal of Heat and Mass Transfer</i> 22, 547-556, 1979.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/Condensation/alpha_Shah_Condensation.html\">Condensation in a tube</a> (web page).</p>
</html>"));
end alpha_Shah_Condensation;
