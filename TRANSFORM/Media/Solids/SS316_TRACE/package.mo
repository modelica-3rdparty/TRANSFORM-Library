within TRANSFORM.Media.Solids;
package SS316_TRACE "SS316: Stainless steel 316 from TRACE"
  // Reference 12-5 (316 stainless steel): “Properties for LMFBR Safety Analysis,” Argonne National Laboratory report ANL-CEN-RSD-76-1 (1976).
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="SS316",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(3000));

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 4184*(0.1097*(state.T - T_reference) + 0.5*3.174e-5*(state.T^2 - T_reference^2));
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    d := 8084 - 4.209e-1*T - 3.894e-5*T^2;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -589 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 9.248 + 1.571e-2*max(state.T, 0);
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 4184*(0.1097 + 3.174e-5*state.T);
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Stainless steel 316 with properties that change with temperature. The density and the conductivity are also those of the thermal-hydraulic code TRAC-PF1 [TRAC1986], an ancestor of TRACE. <code>T</code> in K:</p>
<ul>
<li><code>d = 8084 - 0.4209*T - 3.894e-5*T^2</code> kg/m3 [Kim1975]</li>
<li><code>cp = 4184*(0.1097 + 3.174e-5*T)</code> J/(kg.K) [Kim1975, Eq. 7]</li>
<li><code>lambda = 9.248 + 0.01571*T</code> W/(m.K) [Kim1975]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For the solid only. <code>T_max</code> is 3000 &deg;C, but the steel melts near 1430 &deg;C; above that the formulas are extrapolated and leave out the heat of melting.</li>
<li>Heat capacity: [Kim1975] fitted it to type 316L and recommends it for type 316 too.</li>
<li><code>use_constantDensity = true</code> holds the density at its value for <code>T_density</code>, by default the middle of the range, 1500 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Kim1975] Kim, C. S. <i>Thermophysical Properties of Stainless Steels</i>. ANL-75-55, 1975.</p>
<p>[TRAC1986] <i>TRAC-PF1/MOD1: An Advanced Best-Estimate Computer Program for Pressurized Water Reactor Thermal-Hydraulic Analysis</i>. NUREG/CR-3858, LA-10157-MS, 1986, Tables B-II and B-III.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/SS316_TRACE.html\">Steels and nickel alloys</a> (web page).</p>
</html>"));
end SS316_TRACE;
