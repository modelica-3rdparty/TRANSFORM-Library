within TRANSFORM.Media.Fluids.EthyleneGlycol;
package LinearEthyleneGlycol_50_Water "Ethylene_Glycol_50%Water by Mass | C2H6O2 | cp @ 20 C"
// beta_const adjusted till density matched. kappa left alone
// assumed specific enthalpy at 273.15 is zero
extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
  mediumName="Linear Ethylene Glycol",
  constantJacobian=false,
  reference_p=1e5,
  reference_T=20 + 273.15,
  reference_d=Utilities_EthyleneGlycol_50_Water.d_T(reference_T),
  reference_h=Utilities_EthyleneGlycol_50_Water.cp_T(reference_T)*(reference_T
       - 273.15),
  reference_s=0,
  beta_const=3.53e-4,
  kappa_const=2.89e-10,
  cp_const=Utilities_EthyleneGlycol_50_Water.cp_T(reference_T),
  MM_const=0.0279,
  T_default=20 + 273.15);
    //Note: Kappa is useless
redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta :=Utilities_EthyleneGlycol_50_Water.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda :=Utilities_EthyleneGlycol_50_Water.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>Ethylene glycol and water, 50 % each, for use near 20 &deg;C.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 20 &deg;C and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water\">Utilities_EthyleneGlycol_50_Water</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The functions cover about -18 to 120 &deg;C.</li>
<li>Heat capacity: 3467 J/(kg.K). It rises by 3.1 J/(kg.K) per kelvin; at 100 &deg;C the constant value is 7 % low.</li>
<li>Density: <code>beta_const</code> is 13 % smaller than the slope of the function at 20 &deg;C, and the function is curved. The density is 2 % too high at 100 &deg;C and 3 % too high at 120 &deg;C. For natural circulation enter a <code>beta_const</code> that fits the working range.</li>
<li>The density is for 50 % glycol by volume, the other properties for 50 % by mass.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearEthyleneGlycol_50_Water;
