within TRANSFORM.Media.Solids;
package SS316_TRACE "SS316: Stainless steel 316 from TRACE"
  // Reference 12-5 (316 stainless steel): “Properties for LMFBR Safety Analysis,” Argonne National Laboratory report ANL-CEN-RSD-76-1 (1976).
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="SS316",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(3000));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 426.17*(state.T - T_reference) + 0.5*0.43816*(state.T^2 - T_reference^2)-6.3759e-4/3*(state.T^3 - T_reference^3)+4.4803e-7/4*(state.T^4 - T_reference^4)-1.0729e-10/5*(state.T^5 - T_reference^5);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    d := 8084 - 4.209e-1*T - 3.894e-5*T^2;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -589 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 9.248 + 1.571e-2*max(state.T, 0);
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 426.17 + 0.43816*state.T-6.3759e-4*state.T^2+4.4803e-7*state.T^3-1.0729e-10*state.T^4;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Stainless steel 316 with properties that change with temperature. The coefficients are those of the thermal-hydraulic code TRAC-PF1 [TRAC1986], an ancestor of TRACE. <code>T</code> in K:</p>
<ul>
<li><code>d = 8084 - 0.4209*T - 3.894e-5*T^2</code> kg/m3 [Kim1975]</li>
<li><code>cp = 426.17 + 0.43816*T - 6.3759e-4*T^2 + 4.4803e-7*T^3 - 1.0729e-10*T^4</code> J/(kg.K)</li>
<li><code>lambda = 9.248 + 0.01571*T</code> W/(m.K) [Kim1975]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For the solid only. <code>T_max</code> is 3000 &deg;C, but the steel melts near 1430 &deg;C, and the heat capacity falls above 1790 K and is negative above 2745 K.</li>
<li>Heat capacity: [TRAC1986] gives these coefficients for a temperature in &deg;F; here they are used with K. The result is 3 % higher than in [Kim1975] at 300 K, 1 % higher at 600 K, 5 % lower at 1200 K and 8 % lower at 1700 K.</li>
<li>The heat capacity is the same for types 304 and 316.</li>
<li><code>use_constantDensity = true</code> holds the density at its value for <code>T_density</code>, by default the middle of the range, 1500 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Kim1975] Kim, C. S. <i>Thermophysical Properties of Stainless Steels</i>. ANL-75-55, 1975.</p>
<p>[TRAC1986] <i>TRAC-PF1/MOD1: An Advanced Best-Estimate Computer Program for Pressurized Water Reactor Thermal-Hydraulic Analysis</i>. NUREG/CR-3858, LA-10157-MS, 1986, Tables B-II and B-III.</p>
</html>"));
end SS316_TRACE;
