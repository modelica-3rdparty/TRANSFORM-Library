within TRANSFORM.Media.Solids;
package Rhenium "Pure natural Rhenium"
//cp from http://www.dtic.mil/docs/citations/AD0806940 via lambda ref below
//lambda from http://www.dtic.mil/docs/citations/AD0807299
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Rhenium",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=3453,
    MM_const=0.186207);
    constant Real A = 3.023e-2;
    constant Real B = 5.81e-6;
    constant Real a = 0.601;
    constant Real b = -0.712e-4;

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + (A*state.T + B/2*state.T^2)*4186.8-3.987714e4;
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 20800;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := (a + b*state.T)*100;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := (A + B*state.T)*4186.8;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Rhenium, a metal for high temperature. <code>T</code> in K:</p>
<ul>
<li><code>d = 20800</code> kg/m3</li>
<li><code>cp = 4186.8*(0.03023 + 5.81e-6*T)</code> J/(kg.K)</li>
<li><code>lambda = 60.1 - 0.00712*T</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Heat capacity: 3 % below the 138 J/(kg.K) of [IAEA2008] at 20 &deg;C; density 1 % below its 21020 kg/m3.</li>
<li>Conductivity: it falls with temperature, whereas the recommended values of [Ho1972] have a minimum and then rise. It is 21 % higher than they are at 300 K, 3 % higher at 1500 K and 30 % lower at 2600 K.</li>
<li>Enthalpy: integral of the heat capacity. It is about -1060 J/kg at <code>T_reference</code>, not zero; only differences matter.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
<p>[Ho1972] Ho, C. Y., Powell, R. W. and Liley, P. E. <i>Thermal Conductivity of the Elements</i>. J. Phys. Chem. Ref. Data 1, 279, 1972.</p>
</html>"));
end Rhenium;
