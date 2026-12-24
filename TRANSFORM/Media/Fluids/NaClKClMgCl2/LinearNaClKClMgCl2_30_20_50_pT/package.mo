within TRANSFORM.Media.Fluids.NaClKClMgCl2;
package LinearNaClKClMgCl2_30_20_50_pT "NaClKClMgCl2 | NaCl-KCl-MgCl2 30%-20%-50% | Linear compressibility"
  import elem = TRANSFORM.PeriodicTable.Elements;
// beta_const adjusted till density matched. kappa left alone
// references are based on 800K
// assumed specific enthalpy at 273.15 is zero
extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
  mediumName="Linear NaClKClMgCl2",
  constantJacobian=false,
  reference_p=1e5,
  reference_T=800,
  reference_d=Utilities_30_20_50.d_T(reference_T),
  reference_h=Utilities_30_20_50.cp_T(reference_T)*(reference_T - 273.15),
  reference_s=0,
  beta_const=4.28388e-4,
  kappa_const=2.89e-10,
  cp_const=Utilities_30_20_50.cp_T(reference_T),
  MM_const=0.3*(elem.Na.MM + elem.Cl.MM) + 0.2*(elem.K.MM + elem.Cl.MM) + 0.5*(
      elem.Mg.MM + 2*elem.Cl.MM),
  T_default=800);

redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta :=Utilities_30_20_50.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda :=Utilities_30_20_50.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
annotation (Documentation(info="<html>
<p>NaCl-KCl-MgCl2 with 30-20-50 mol %, with the older of two sets of data (<code>option = 1</code>).</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 800 K and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.NaClKClMgCl2.Utilities_30_20_50\">Utilities_30_20_50</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Density from 420 to 610 &deg;C, viscosity from 400 to 550 &deg;C.</li>
<li>Heat capacity and conductivity are one value each for all temperatures.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.NaClKClMgCl2.Utilities_30_20_50\">Utilities_30_20_50</a> over its range.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearNaClKClMgCl2_30_20_50_pT;
