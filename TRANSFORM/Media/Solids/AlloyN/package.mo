within TRANSFORM.Media.Solids;
package AlloyN "AlloyN: Material properties for Alloy-N (R)"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="alloyN",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 4.614019521e-4*(state.T^3 - T_reference^3)/3 - 0.3402230706309*(state.T^2 - T_reference^2)/2 + 488.9450478878976*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 8860;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 1.4642857143e-5*state.T^2 - 3.20821428571e-4*state.T + 9.766543865178583;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 4.614019521e-4*state.T^2 - 0.3402230706309*state.T + 488.9450478878976;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Alloy N (Hastelloy N), a nickel alloy with molybdenum and chromium for molten fluoride salts. <code>T</code> in K:</p>
<ul>
<li><code>d = 8860</code> kg/m3 [Haynes]</li>
<li><code>cp = 4.614019521e-4*T^2 - 0.3402230706309*T + 488.9450478878976</code> J/(kg.K)</li>
<li><code>lambda = 1.4642857143e-5*T^2 - 3.20821428571e-4*T + 9.76654</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Conductivity: within 2 % of the table of the supplier, 200 to 700 &deg;C [Haynes].</li>
<li>Heat capacity: within 8 % of measurements from 280 to 760 &deg;C [GeorgiaTech].</li>
<li>Above 800 &deg;C both curves rise steeply and are extrapolated. The alloy melts from 1300 to 1400 &deg;C, below <code>T_max</code>.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<p><a href=\"modelica://TRANSFORM.Media.Solids.Hastelloy_N_Haynes\">Hastelloy_N_Haynes</a> is the same alloy with a constant heat capacity.</p>
<h4>References</h4>
<p>[Haynes] Haynes International. <i>HASTELLOY N alloy</i>. Brochure H-2052.</p>
<p>[GeorgiaTech] Georgia Institute of Technology. <i>Thermophysical Properties Database of Gen3 CSP Materials: Hastelloy N</i>.</p>
</html>"));
end AlloyN;
