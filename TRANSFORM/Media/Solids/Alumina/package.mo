within TRANSFORM.Media.Solids;
package Alumina "Alumina Al2-O3"

  // http://www.haynesintl.com/alloys/alloy-portfolio_/Corrosion-resistant-Alloys/hastelloy-n-alloy/physical-properties

  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Al2_O3",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    // Integral of the heat capacity below
    h := h_reference + 1117*(state.T - T_reference) + 0.07*((state.T-273.15)^2 - (T_reference-273.15)^2)
      + 411/0.006*(exp(-0.006*(state.T-273.15)) - exp(-0.006*(T_reference-273.15)));
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 3950; //kg/m^3
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit divides by zero at -243 K and is negative below it, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 5.85 + 15360*exp(-0.002*(max(state.T, 0)-273.15))/((max(state.T, 0)-273.15)+516); //W/m*K
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 1117+0.14*(state.T-273.15)-411*exp(-0.006*(state.T-273.15)); //(J/kg*k)
  end specificHeatCapacityCp;
annotation (Documentation(info="<html>
<p>Sintered alpha alumina, <code>Al2O3</code>. <code>t</code> in &deg;C:</p>
<ul>
<li><code>d = 3950</code> kg/m3</li>
<li><code>cp = 1117 + 0.14*t - 411*exp(-0.006*t)</code> J/(kg.K)</li>
<li><code>lambda = 5.85 + 15360*exp(-0.002*t)/(t + 516)</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The source of the formulas is not known. From 25 to 1000 &deg;C the heat capacity is within 4 % and the conductivity within 14 % of [Auerkari1996].</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Auerkari1996] Auerkari, P. <i>Mechanical and Physical Properties of Engineering Alumina Ceramics</i>. VTT Research Notes 1792, 1996, Eqs. 3 and 5.</p>
</html>"));
end Alumina;
