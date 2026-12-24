within TRANSFORM.Media.Fluids.Sodium;
package Sodium_simpleLinear "Sodium: Simple, linear properties"
  /*
Properties have been calculated based on a weighted average basis between T_min and T_max
*/
  constant Modelica.Media.Interfaces.Types.Basic.FluidConstants[1]
    simpleSodiumConstants(
    each chemicalFormula="Na",
    each structureFormula="Na",
    each casRegistryNumber="7440-23-5",
    each iupacName="sodium",
    each molarMass=0.02298976928);

  extends TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other(
    mediumName="SimpleLiquidSodium",
    cp_T_coef={7.4338e-3,1.287e3},
    d_T_coef={-0.24093,1.0196e3},
    eta_T_coef={-3.0655e-7,5.2303e-4},
    lambda_T_coef={-0.043096,99.3504},
    a_T_coef={-0.54835,2.7331e3},
    cp_const=1251,
    cv_const=1076,
    d_const=863,
    eta_const=2.9957e-4,
    lambda_const=71.016,
    a_const=2377,
    T_min=273.15,
    T_max=1400,
    T0=298.15,
    MM_const=0.02298976928,
    T_default = 800,
    fluidConstants=simpleSodiumConstants);

  annotation (Documentation(info="<html>
<p>Liquid sodium in which density, heat capacity, viscosity, conductivity and velocity of sound are straight lines in temperature, <code>T</code> in K:</p>
<ul>
<li><code>d = 1019.6 - 0.24093*T</code> kg/m3</li>
<li><code>cp = 1287 + 7.4338e-3*T</code> J/(kg.K)</li>
<li><code>eta = 5.2303e-4 - 3.0655e-7*T</code> Pa.s</li>
<li><code>lambda = 99.3504 - 0.043096*T</code> W/(m.K)</li>
<li><code>a = 2733.1 - 0.54835*T</code> m/s</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Density within 0.3 %, heat capacity within 3.5 % and conductivity within 4 % of [Fink1995] from 500 to 1200 K.</li>
<li>Viscosity: a straight line cannot follow it. It is 9 % too low at 510 K, 23 % too high at 840 K and 16 % too high at 1060 K. Use <a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT\">LinearSodium_pT</a> where friction matters.</li>
<li>The pressure has no effect on the density.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end Sodium_simpleLinear;
