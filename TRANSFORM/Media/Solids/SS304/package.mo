within TRANSFORM.Media.Solids;
package SS304 "SS304: Stainless steel 304"
  // Fits are taken from aksteel.com for 304 steel.
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="SS304",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 500*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 8030;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -873 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 11.34905 + 0.013*max(state.T, 0);
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 500;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Stainless steel 304 with constant density and heat capacity. <code>T</code> in K:</p>
<ul>
<li><code>d = 8030</code> kg/m3</li>
<li><code>cp = 500</code> J/(kg.K)</li>
<li><code>lambda = 11.34905 + 0.013*T</code> W/(m.K)</li>
</ul>
<p>All values from [AKSteel].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Heat capacity: the mean from 0 to 100 &deg;C. At 700 &deg;C type 316 has about 590 J/(kg.K) [IAEA2008]. <a href=\"modelica://TRANSFORM.Media.Solids.SS304_TRACE\">SS304_TRACE</a> includes the change with temperature.</li>
<li>Conductivity: straight line through the values of the supplier at 100 and 500 &deg;C, 16.2 and 21.4 W/(m.K).</li>
<li>The steel starts to melt at 1399 &deg;C, below <code>T_max</code>.</li>
</ul>
<h4>References</h4>
<p>[AKSteel] AK Steel. <i>304/304L Stainless Steel</i>. Product data bulletin.</p>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end SS304;
