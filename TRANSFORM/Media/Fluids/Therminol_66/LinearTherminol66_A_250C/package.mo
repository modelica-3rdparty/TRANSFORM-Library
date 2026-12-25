within TRANSFORM.Media.Fluids.Therminol_66;
package LinearTherminol66_A_250C "Therminol 66 | cp @ 250 C"
// beta_const adjusted till density matched. kappa left alone
// assumed specific enthalpy at 273.15 is zero
  extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
    mediumName="Linear Therminol 66",
    constantJacobian=false,
    reference_p=1e5,
    reference_T=250 + 273.15,
    reference_d=Utilities_Therminol_66.d_T(reference_T),
    reference_h=Utilities_Therminol_66.cp_T(reference_T)*(reference_T - 273.15),
    reference_s=0,
    beta_const=8.77e-4,
    kappa_const=2.89e-10,
    cp_const=Utilities_Therminol_66.cp_T(reference_T),
    MM_const=0.252,
    T_default=250 + 273.15);
    //Note: Kappa is useless
redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta :=Utilities_Therminol_66.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda :=Utilities_Therminol_66.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>Therminol 66, a heat transfer oil, for use near 250 &deg;C.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 250 &deg;C and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66\">Utilities_Therminol_66</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The functions cover 0 to 380 &deg;C.</li>
<li>Heat capacity: 2380 J/(kg.K). It rises by 3.8 J/(kg.K) per kelvin, so at 150 &deg;C the constant value is 18 % high.</li>
<li>Density: <code>beta_const</code> is 4 % smaller than the slope of the function. The density is within 1.3 % of it from 0 to 380 &deg;C.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearTherminol66_A_250C;
