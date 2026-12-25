within TRANSFORM.Media.Fluids.NaNO3KNO3;
package LinearNaNO3KNO3_6040mass_pT
  "NaNO3-KNO3 | 60%-40% by mass | Linear compressibility"
// https://www.osti.gov/servlets/purl/786629/ Section 1.6.3
// beta_const adjusted till density matched. kappa left alone
// references are based on 800K
// assumed specific enthalpy at 273.15 is zero
extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
  mediumName="Linear NaNO3-KNO3 60-40 mass",
  constantJacobian=false,
  reference_p=1e5,
  reference_T=450+273.15,
  reference_d=NaNO3KNO3.Utilities_NaNO3KNO3_6040mass.d_T(
                                  reference_T),
  reference_h=NaNO3KNO3.Utilities_NaNO3KNO3_6040mass.cp_T(
                                   reference_T)*(reference_T - 273.15),
  reference_s=0,
  beta_const=3.5258e-4,
  kappa_const=2.89e-10,
  cp_const=NaNO3KNO3.Utilities_NaNO3KNO3_6040mass.cp_T(
                                reference_T),
  MM_const=0.0908,
  T_default=450+273.15);

redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
    eta := NaNO3KNO3.Utilities_NaNO3KNO3_6040mass.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
    lambda := NaNO3KNO3.Utilities_NaNO3KNO3_6040mass.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>Solar salt, NaNO3-KNO3 with 60-40 % by mass, for heat storage.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 450 &deg;C and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass\">Utilities_NaNO3KNO3_6040mass</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>From 300 to 600 &deg;C.</li>
<li>Heat capacity: 1520 J/(kg.K), within 2 % of the function from 300 to 600 &deg;C.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass\">Utilities_NaNO3KNO3_6040mass</a> over its range.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearNaNO3KNO3_6040mass_pT;
