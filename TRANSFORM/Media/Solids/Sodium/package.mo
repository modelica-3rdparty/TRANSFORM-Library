within TRANSFORM.Media.Solids;
package Sodium "Liquid Sodium: thermal properties of liquid sodium"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Na_liquid",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 1251*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 791;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 58.41;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 1251;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Liquid sodium that does not flow, with constant properties, for conduction models such as a sodium layer between fuel and cladding.</p>
<p><code>d = 791</code> kg/m3, <code>cp = 1251</code> J/(kg.K), <code>lambda = 58.41</code> W/(m.K).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Values for about 670 &deg;C: density and heat capacity agree there with [IAEA2008], whose conductivity is 62.6 W/(m.K), 7 % higher.</li>
<li>At 200 &deg;C the density of sodium is about 900 kg/m3 and the conductivity about 80 W/(m.K).</li>
<li>For sodium that flows, see <a href=\"modelica://TRANSFORM.Media.Fluids.Sodium\">Sodium</a>.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end Sodium;
