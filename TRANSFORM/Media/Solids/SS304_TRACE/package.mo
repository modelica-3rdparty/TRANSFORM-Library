within TRANSFORM.Media.Solids;
package SS304_TRACE "SS304: Stainless steel 304 from TRACE"
  // Reference 12-4 (304 stainless steel): J. C. Spanner, editor, “Nuclear Systems Materials Handbook—Vol. 1 Design Data,” Hanford Engineering Development Laboratory report TID-26666 (1976).
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="SS304",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(3000));

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 4184*(0.1122*(state.T - T_reference) + 0.5*3.222e-5*(state.T^2 - T_reference^2));
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    d := 7984 - 2.651e-1*T - 1.158e-4*T^2;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -502 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 8.116 + 1.618e-2*max(state.T, 0);
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 4184*(0.1122 + 3.222e-5*state.T);
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Stainless steel 304 with properties that change with temperature. The density and the conductivity are also those of the thermal-hydraulic code TRAC-PF1 [TRAC1986], an ancestor of TRACE. <code>T</code> in K:</p>
<ul>
<li><code>d = 7984 - 0.2651*T - 1.158e-4*T^2</code> kg/m3 [Kim1975]</li>
<li><code>cp = 4184*(0.1122 + 3.222e-5*T)</code> J/(kg.K) [Kim1975, Eq. 5]</li>
<li><code>lambda = 8.116 + 0.01618*T</code> W/(m.K) [Kim1975]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For the solid only. <code>T_max</code> is 3000 &deg;C, but the steel melts near 1430 &deg;C; above that the formulas are extrapolated and leave out the heat of melting.</li>
<li>Heat capacity: [Kim1975] fitted it to type 304L and recommends it for type 304 too.</li>
<li><code>use_constantDensity = true</code> holds the density at its value for <code>T_density</code>, by default the middle of the range, 1500 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Kim1975] Kim, C. S. <i>Thermophysical Properties of Stainless Steels</i>. ANL-75-55, 1975.</p>
<p>[TRAC1986] <i>TRAC-PF1/MOD1: An Advanced Best-Estimate Computer Program for Pressurized Water Reactor Thermal-Hydraulic Analysis</i>. NUREG/CR-3858, LA-10157-MS, 1986, Tables B-II and B-III.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/SS304_TRACE.html\">Steels and nickel alloys</a> (web page).</p>
</html>"));
end SS304_TRACE;
