within TRANSFORM.Media.Solids;
package ZrNb_E125 "ZrNb E125: zirconium alloy with 2.5 % niobium"
  /*
Zirconium-niobium (2.5%) alloy type N-2.5 (E-125).

IAEA. Thermophysical Properties of Materials for Nuclear Engineering:
A Tutorial and Collection of Data. IAEA-THPH. ISBN 978-92-0-106508-7. 2008

lambda => pg. 158 eq. 6.22
d => pg. 158 eq. 6.20
cp => pg 158 eq. 6.21
*/
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="ZrNb_E125",
    T_min=1,
    T_max=1100);

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 221*(state.T - T_reference) + 0.172*(state.T^2 - T_reference^2)/2 - 5.87e-5*(state.T^3 - T_reference^3)/3;
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    d := 6657 - 0.2861*T;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -1217 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 14 + 0.0115*max(state.T, 0);
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 221 + 0.172*state.T - 5.87e-5*state.T^2;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Zirconium alloy with 2.5 % niobium (E125), a material for fuel cladding and pressure tubes. <code>T</code> in K:</p>
<ul>
<li><code>d = 6657 - 0.2861*T</code> kg/m3 [IAEA2008, Eq. 6.20]</li>
<li><code>cp = 221 + 0.172*T - 5.87e-5*T^2</code> J/(kg.K) [IAEA2008, Eq. 6.21]</li>
<li><code>lambda = 14 + 0.0115*T</code> W/(m.K) [IAEA2008, Eq. 6.22]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Heat capacity and conductivity are stated for 300 to 1100 K. The package starts at 1 K.</li>
<li>The change of phase at 1140 K and the heat it takes, 40 kJ/kg, are not included.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end ZrNb_E125;
