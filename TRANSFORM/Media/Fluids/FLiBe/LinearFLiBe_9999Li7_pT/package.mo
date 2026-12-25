within TRANSFORM.Media.Fluids.FLiBe;
package LinearFLiBe_9999Li7_pT "FLiBe (7Li) | LiF-BeF2 66%-34% 99.99% enriched Li-7 | Linear compressibility"
  // ORNL-TM-3832 Table 3
// beta_const adjusted till density matched. kappa left alone
// references are based on 800K
// assumed specific enthalpy at 273.15 is zero
extends TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid(
  mediumName="Linear FLiBe",
  constantJacobian=false,
  reference_p=1e5,
  reference_T=800,
  reference_d=Utilities_9999Li7.d_T(reference_T),
  reference_h=Utilities_9999Li7.cp_T(reference_T)*(reference_T - 273.15),
  reference_s=0,
  beta_const=2.106645e-4,
  kappa_const=2.89e-10,
  cp_const=Utilities_9999Li7.cp_T(reference_T),
  MM_const=0.033,
  T_default=800);

redeclare function extends dynamicViscosity "Dynamic viscosity"
algorithm
  eta :=Utilities_9999Li7.eta_T(state.T);
  annotation(Inline=true);
end dynamicViscosity;

redeclare function extends thermalConductivity
    "Thermal conductivity"
algorithm
  lambda :=Utilities_9999Li7.lambda_T(state.T);
  annotation(Inline=true);
end thermalConductivity;
  annotation (Documentation(info="<html>
<p>FLiBe, LiF-BeF2 with 66-34 mol % and lithium enriched to 99.99 % Li-7, as in the design of a molten salt demonstration reactor.</p>
<p>The density is linear in temperature and pressure and the heat capacity is constant (<a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid\">PartialLinearFluid</a>). Both are taken at 800 K and 1 bar from the functions of <a href=\"modelica://TRANSFORM.Media.Fluids.FLiBe.Utilities_9999Li7\">Utilities_9999Li7</a>. Viscosity and conductivity follow the temperature. The pages of those functions give the equations and the sources.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Only for the liquid; the source gives no range.</li>
<li>Heat capacity: the source gives one value for all temperatures.</li>
<li>Density: agrees with the function of <a href=\"modelica://TRANSFORM.Media.Fluids.FLiBe.Utilities_9999Li7\">Utilities_9999Li7</a> over its range.</li>
<li>The compressibility <code>kappa_const</code> is an assumed value, not data of this liquid.</li>
<li>Specific enthalpy: zero at 273.15 K.</li>
</ul>
</html>"));
end LinearFLiBe_9999Li7_pT;
