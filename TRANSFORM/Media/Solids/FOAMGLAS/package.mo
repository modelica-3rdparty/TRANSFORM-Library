within TRANSFORM.Media.Solids;
package FOAMGLAS "FOAMGLAS One"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="FiberGlassGeneric",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 770.0*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 117;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 2.59916e-07*((state.T-273.15)^2) + 1.40496e-04*(state.T-273.15)+3.846e-02; //At 204C from Data Sheet
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 770.0;
  end specificHeatCapacityCp;
annotation (Documentation(info="<html>
<p>Cellular glass insulation, from the data sheet of the supplier [Owens]. <code>t</code> in &deg;C:</p>
<ul>
<li><code>d = 117</code> kg/m3</li>
<li><code>cp = 770</code> J/(kg.K)</li>
<li><code>lambda = 0.03846 + 1.40496e-4*t + 2.59916e-7*t^2</code> W/(m.K), fitted to the values of the data sheet from 10 to 204 &deg;C</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li><code>T_max</code> is 1500 &deg;C, but the supplier allows the material up to 482 &deg;C only.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Owens] Owens Corning. <i>FOAMGLAS ONE insulation</i>, data sheet. https://www.foamglas.com/en-us/products/blocks/one-standard-us</p>
</html>"));
end FOAMGLAS;
