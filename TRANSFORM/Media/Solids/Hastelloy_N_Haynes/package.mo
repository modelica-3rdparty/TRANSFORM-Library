within TRANSFORM.Media.Solids;
package Hastelloy_N_Haynes "Hastelloy-N from Haynes International"

  // http://www.haynesintl.com/alloys/alloy-portfolio_/Corrosion-resistant-Alloys/hastelloy-n-alloy/physical-properties

  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Alloy_N",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 577.7784*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 8860;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 1.928571e-5*state.T^2 - 7.407214e-3*state.T + 1.235864e1;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 577.7784;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Hastelloy N (alloy N) with a constant heat capacity. <code>T</code> in K:</p>
<ul>
<li><code>d = 8860</code> kg/m3 [Haynes]</li>
<li><code>cp = 577.7784</code> J/(kg.K)</li>
<li><code>lambda = 1.928571e-5*T^2 - 7.407214e-3*T + 12.35864</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Conductivity: within 3 % of the table of the supplier, 200 to 700 &deg;C [Haynes]. Above, it is extrapolated.</li>
<li>Heat capacity: right for 640 to 800 &deg;C, but 17 to 22 % above measurements from 280 to 500 &deg;C [GeorgiaTech]. <a href=\"modelica://TRANSFORM.Media.Solids.AlloyN\">AlloyN</a> follows the change with temperature.</li>
<li>The alloy melts from 1300 to 1400 &deg;C, below <code>T_max</code>.</li>
</ul>
<h4>References</h4>
<p>[Haynes] Haynes International. <i>HASTELLOY N alloy</i>. Brochure H-2052.</p>
<p>[GeorgiaTech] Georgia Institute of Technology. <i>Thermophysical Properties Database of Gen3 CSP Materials: Hastelloy N</i>.</p>
</html>"));
end Hastelloy_N_Haynes;
