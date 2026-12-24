within TRANSFORM.Media.Fluids.NaK;
package LinearNaK_22_78_pT "NaK | NaK 22%-78% | Linear compressibility"
  // THERMOPHYSICAL PROPERTIES OF MATERIALS FOR NUCLEAR ENGINEERING
  // beta_const adjusted till density matched. kappa left alone
  // assumed specific enthalpy at 273.15 is zero
  extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
    mediumName="Linear NaK",
    constantJacobian=false,
    reference_p=1e5,
    reference_T=550,
    reference_d=TRANSFORM.Media.Fluids.NaK.Utilities_22_78.d_T(reference_T),
    reference_h=TRANSFORM.Media.Fluids.NaK.Utilities_22_78.cp_T(reference_T)*(
        reference_T - 273.15),
    reference_s=0,
    beta_const=3.0286e-4,
    kappa_const=2.89e-10,
    cp_const=TRANSFORM.Media.Fluids.NaK.Utilities_22_78.cp_T(reference_T),
    MM_const=0.0339,
    T_default=800);

  redeclare function extends dynamicViscosity "Dynamic viscosity"
  algorithm
    eta := TRANSFORM.Media.Fluids.NaK.Utilities_22_78.eta_T(state.T);
    annotation (Inline=true);
  end dynamicViscosity;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := TRANSFORM.Media.Fluids.NaK.Utilities_22_78.lambda_T(state.T);
    annotation (Inline=true);
  end thermalConductivity;
  annotation (Documentation(info="<html>
<p>NaK with 22 % sodium and 78 % potassium by mass.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 550 K and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.NaK.Utilities_22_78\">Utilities_22_78</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The functions cover 273 to 1573 K for the heat capacity and conductivity and 273 to 1273 K for the density.</li>
<li>Heat capacity: 892 J/(kg.K). From 273 to 1100 K the function stays between 871 and 973.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.NaK.Utilities_22_78\">Utilities_22_78</a> over its range.</li>
<li>Viscosity: up to 10 % off to 783 K, and too high above.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearNaK_22_78_pT;
