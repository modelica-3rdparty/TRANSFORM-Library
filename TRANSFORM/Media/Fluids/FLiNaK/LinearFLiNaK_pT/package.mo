within TRANSFORM.Media.Fluids.FLiNaK;
package LinearFLiNaK_pT "FLiNaK | LiF-NaF-KF 46.5%-11.5%-42% | Linear compressibility"
// beta_const adjusted till density matched. kappa left alone
// references are based on 800K
// assumed specific enthalpy at 273.15 is zero
  extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
    mediumName="Linear FLiNaK",
    constantJacobian=false,
    reference_p=1e5,
    reference_T=800,
    reference_d=Utilities.d_T(reference_T),
    reference_h=Utilities.cp_T(reference_T)*(reference_T-273.15),
    reference_s=0,
    beta_const=3.40327e-4,
    kappa_const=2.89e-10,
    cp_const=Utilities.cp_T(reference_T),
    MM_const=0.0413,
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
<p>FLiNaK, LiF-NaF-KF with 46.5-11.5-42 mol %.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 800 K and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.FLiNaK.Utilities\">Utilities</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For the liquid, above 454 &deg;C.</li>
<li>Heat capacity: the source gives one value for all temperatures.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.FLiNaK.Utilities\">Utilities</a> over its range.</li>
<li>Conductivity: 0.83 W/(m.K) at 800 K comes from a general equation for salts; a measurement gave 0.60.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearFLiNaK_pT;
