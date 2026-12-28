within TRANSFORM.Media.Fluids.DOWTHERM;
package LinearDOWTHERM_A_95C "DOWTHERM A | cp @ 95 C"
// beta_const adjusted till density matched. kappa left alone
// assumed specific enthalpy at 273.15 is zero
  extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
    mediumName="Linear DOWTHERM A",
    constantJacobian=false,
    reference_p=1e5,
    reference_T=95+273.15,
    reference_d=Utilities_DOWTHERM_A.d_T(reference_T),
    reference_h=Utilities_DOWTHERM_A.cp_T(reference_T)*(reference_T - 273.15),
    reference_s=0,
    beta_const=8.94016e-4,
    kappa_const=2.89e-10,
    cp_const=Utilities_DOWTHERM_A.cp_T(reference_T),
    MM_const=0.166,
    T_default=95+273.15);

redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta :=Utilities_DOWTHERM_A.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda :=Utilities_DOWTHERM_A.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>DOWTHERM A, a heat transfer oil of diphenyl oxide and biphenyl, for use near 95 &deg;C.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 95 &deg;C and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A\">Utilities_DOWTHERM_A</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Liquid from 12 &deg;C; the functions are fitted from 15 to 300 &deg;C, the viscosity from 15 to 405 &deg;C.</li>
<li>Heat capacity: 1785 J/(kg.K). It rises by 2.8 J/(kg.K) per kelvin, so at 200 &deg;C the constant value is 14 % low.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A\">Utilities_DOWTHERM_A</a> over its range.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/DOWTHERM/LinearDOWTHERM_A_95C.html\">Heat transfer oils, glycol and engine oil</a> (web page).</p>
</html>"));
end LinearDOWTHERM_A_95C;
