within TRANSFORM.Media.Fluids.NaFZrF4;
package LinearNaFZrF4_pT "NaFZrF4 | NaF-ZrF4 59.5%-40.5% | Linear compressibility"
// beta_const adjusted till density matched. kappa left alone
// references are based on 800K
// assumed specific enthalpy at 273.15 is zero
  extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
    mediumName="Linear NaFZrF4",
    constantJacobian=false,
    reference_p=1e5,
    reference_T=800,
    reference_d=Utilities.d_T(reference_T),
    reference_h=Utilities.cp_T(reference_T)*(reference_T-273.15),
    reference_s=0,
    beta_const=2.8532e-4,
    kappa_const=2.89e-10,
    cp_const=Utilities.cp_T(reference_T),
    MM_const=0.0927,
    T_default = 800);

redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta := Utilities.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda := Utilities.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>NaF-ZrF4 with 59.5-40.5 mol %.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 800 K and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.NaFZrF4.Utilities\">Utilities</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For the liquid, above 500 &deg;C.</li>
<li>Heat capacity: the source gives one value for all temperatures.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.NaFZrF4.Utilities\">Utilities</a> over its range.</li>
<li>The viscosity was measured with 57-43 mol %, and the conductivity is an estimate.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearNaFZrF4_pT;
