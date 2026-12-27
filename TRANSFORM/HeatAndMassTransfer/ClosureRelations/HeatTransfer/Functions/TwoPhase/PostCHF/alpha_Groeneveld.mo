within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF;
function alpha_Groeneveld "Groeneveld | Post-CHF | Upward flow in vertical tubes and annular gaps"
  // VDI Heat Atlas H3.6-2.2 pg. 873
  // Upward Flow Through Straight Vertical Tubes and Annular Gaps Under Thermodynamic Equilibrium
  input SI.Length D_hyd "Hydraulic diameter";
  input SI.Area crossArea "Cross-sectional flow area";
  input SI.MassFlowRate m_flow "Mass flow rate";
  input SItf.NonDim x_abs "Absolute quality";
  input SI.DynamicViscosity mu_vsat
    "Vapor phase saturated dynamic viscosity";
  input SI.Density rho_lsat "Saturated liquid density";
  input SI.Density rho_vsat "Saturated vapor density";
  input SI.ThermalConductivity lambda_vsat "Vapor phase thermal conductivity";
  input SI.PrandtlNumber Pr_vw
    "Prandtl number for the vapor at the wall temperature";
  output SI.CoefficientOfHeatTransfer alpha "Coefficient of heat transfer";
  output Real status "0 inside the limits, +1 density ratio above 6, +10 mass flux below 2000";
protected
  Real A=0.00327;
  Real B=0.9;
  Real C=1.32;
  Real D=-1.5;
  Real Re "Vapor phase Reynolds number";
  Real Nu "Nusselt number of vapor phase";
  Real Y;
  Real status_p=if rho_lsat/rho_vsat > 6 then 1 else 0 "Pressure status";
  Real status_G=if abs(m_flow)/crossArea < 2000 then 10 else 0 "Mass flux status";
algorithm
  status := status_p + status_G;
  Re := D_hyd*abs(m_flow)/(crossArea*mu_vsat);
  // Above 0.5 in the range of the correlation; at low pressure it falls below 0, where the power has no meaning: held at 0.25
  Y := 1 - 0.1*((rho_lsat/rho_vsat - 1)*(1 - x_abs))^0.4;
  Nu := A*(Re*(x_abs + rho_vsat/rho_lsat*(1 - x_abs)))^B*Pr_vw^C*max(0.25,Y)^D;
  alpha := Nu*lambda_vsat/D_hyd;
  annotation (Documentation(info="<html>
<p>Heat transfer coefficient past the critical heat flux, where droplets flow in vapor that wets the wall, for upward flow in vertical tubes and annular gaps [VDI2010, H3.6; IAEA2001, Eq. 25]. Vapor and droplets are taken as in thermal equilibrium: the heat flux is <code>alpha</code> times the difference between wall and saturation temperature.</p>
<h4>Equations</h4>
<pre>alpha*D_hyd/lambda_vsat = 0.00327*(G*D_hyd/mu_vsat*(x_abs + rho_vsat/rho_lsat*(1 - x_abs)))^0.9*Pr_vw^1.32*Y^(-1.5)
Y = 1 - 0.1*((rho_lsat/rho_vsat - 1)*(1 - x_abs))^0.4,  G = abs(m_flow)/crossArea</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For water at 34 to 215 bar, a mass flux of 700 to 5300 kg/(m2.s) and a quality of 0.1 to 0.9 [IAEA2001, Table 4.7].</li>
<li><code>status</code> shows where equilibrium is doubtful, because the density ratio or the mass flux is outside its limit. The coefficient is calculated all the same, and is then too high if the vapor is superheated. <code>alpha_GroeneveldDelorme</code> accounts for that.</li>
<li>At low pressure <code>Y</code> would fall below zero. It is held at 0.25, so results there are no more than an extrapolation.</li>
<li>The exponent 0.9 is 0.901 in [IAEA2001], which gives a coefficient about 1 % higher.</li>
</ul>
<h4>References</h4>
<p>[VDI2010] <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[IAEA2001] <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, International Atomic Energy Agency, 2001.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/PostCHF/alpha_Groeneveld.html\">Heat transfer after dryout</a> (web page).</p>
</html>"));
end alpha_Groeneveld;
