within TRANSFORM.Media.Solids;
package HT9 "HT9: Material properties for HT9 a series 400 type stainless steel"
  // Density and heat capacity are taken from aksteel.com for 400 steel. This is close.
  // Conductivity: L. Leibowitz and R. A. Blomquist, Int. J. Thermophysics 9 (1988) 873, Eqs. 6 and 7.
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="HT9",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 460*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 7470;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // Eq. 6 holds below 1027 K (ferrite), Eq. 7 above 1050 K (austenite); joined smoothly in between.
    // max(state.T, 0): below 0 K Eq. 6 reaches zero at -530 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := TRANSFORM.Math.spliceTanh(
      12.027 + 1.218e-2*max(state.T, 0),
      17.622 + 2.428e-2*max(state.T, 0) - 1.696e-5*max(state.T, 0)^2,
      state.T - 1038.5,
      11.5);
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 460;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>HT9, a steel with 12 % chromium for fuel cladding. <code>T</code> in K:</p>
<ul>
<li><code>d = 7470</code> kg/m3</li>
<li><code>cp = 460</code> J/(kg.K)</li>
<li><code>lambda = 17.622 + 2.428e-2*T - 1.696e-5*T^2</code> W/(m.K) below 1027 K [Leibowitz1988, Eq. 6]</li>
<li><code>lambda = 12.027 + 1.218e-2*T</code> W/(m.K) above 1050 K [Leibowitz1988, Eq. 7], joined smoothly in between</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The conductivity was measured up to 1200 K. The package goes on to 1500 &deg;C with the same line.</li>
<li>Density and heat capacity are constant values for stainless steels of the 400 series, not for HT9 itself.</li>
<li>The change from ferrite to austenite near 1040 K and the heat it takes are not in the heat capacity.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Leibowitz1988] Leibowitz, L., Blomquist, R. A. <i>Thermal Conductivity and Thermal Expansion of Stainless Steels D9 and HT9</i>. International Journal of Thermophysics 9, 873, 1988.</p>
</html>"));
end HT9;
