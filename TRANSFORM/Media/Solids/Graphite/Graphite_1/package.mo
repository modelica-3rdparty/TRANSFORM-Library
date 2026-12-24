within TRANSFORM.Media.Solids.Graphite;
package Graphite_1 "Graphite | fluence = 0.2e25 [n/m2]"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Graphite",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));
  constant Real c1(unit="J/(kg.K)") = -143.9883;
  constant Real c2(unit="J/(kg.K2)") = 3.6677;
  constant Real c3(unit="J/(kg.K3)") = -0.0022;
  constant Real c4(unit="J/(kg.K4)") = 4.6251e-7;

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + c1*(state.T - T_reference) + c2*(state.T^2 - T_reference^2)/2 + c3*(state.T^
      3 - T_reference^3)/3 + c4*(state.T^4 - T_reference^4)/4;
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 1776.66;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -3365 K, where a solver searching for a start
    // can find a false steady state with no conduction (see Solids.SS316). No value at a real
    // temperature changes.
    lambda := 90.1445 - 3.64930e-2*max(state.T, 0) - 3.42932e-6*max(state.T, 0)^2 + 4.56817e-9*max(state.T, 0)^3;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := c1 + c2*state.T + c3*state.T^2 + c4*state.T^3;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Nuclear graphite, irradiated with a fluence of 0.2e25 neutrons/m2. <code>T</code> in K:</p>
<ul>
<li><code>d = 1776.66</code> kg/m3</li>
<li><code>cp = -143.9883 + 3.6677*T - 2.2e-3*T^2 + 4.6251e-7*T^3</code> J/(kg.K)</li>
<li><code>lambda = 90.1445 - 3.64930e-2*T - 3.42932e-6*T^2 + 4.56817e-9*T^3</code> W/(m.K), which is 79.0 at 300 K and 49.3 at 1200 K</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Heat capacity: 8 % above [IAEA2008] at 25 &deg;C, within 3 % of it from 500 to 1700 K. Irradiation does not change it here.</li>
<li>Conductivity: the source of the curve and the temperature of irradiation are not known. Grades of graphite differ; compare it with data for the grade in use.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end Graphite_1;
