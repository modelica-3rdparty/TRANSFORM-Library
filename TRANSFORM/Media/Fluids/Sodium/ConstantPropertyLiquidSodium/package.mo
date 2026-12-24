within TRANSFORM.Media.Fluids.Sodium;
package ConstantPropertyLiquidSodium "Sodium: Simple liquid sodium medium (incompressible, constant data)"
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

  extends Modelica.Media.Interfaces.PartialSimpleMedium(
    mediumName="SimpleLiquidSodium",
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
<p>Liquid sodium with constant properties: density 863 kg/m3, heat capacity 1251 J/(kg.K), viscosity 2.9957e-4 Pa.s, conductivity 71.0 W/(m.K).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The values fit a temperature of about 640 K; the heat capacity there is 3 % higher [Fink1995].</li>
<li>The density does not change with temperature, so there is no natural circulation. At 800 K it is 4 % too high, the viscosity 33 % and the conductivity 13 %.</li>
<li>For larger ranges use <a href=\"modelica://TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT\">LinearSodium_pT</a>.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end ConstantPropertyLiquidSodium;
