within TRANSFORM.Media.Solids;
package B4C "Boron carbide, a neutron absorber"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="B4C",
    T_min=273.15,
    T_max=2700,
    MM_const=0.055255);
  constant Real A=95.99853 "Molar heat capacity A + B*t + C*t^2 + D*t^3 + E/t^2 [J/(mol.K)], t = T/1000";
  constant Real B=23.16513;
  constant Real C=-0.409604;
  constant Real D=0.081414;
  constant Real E=-4.395208;

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  protected
    Real t=state.T/1000;
    Real t_ref=T_reference/1000;
  algorithm
    h := h_reference + (A*(t - t_ref) + B/2*(t^2 - t_ref^2) + C/3*(t^3 - t_ref^3) + D/4*(t^4 - t_ref^4) - E*(1/t - 1/t_ref))*1000/MM_const;
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  algorithm
    d := 2520;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): the value at 0 K is held below it (see SS316).
    lambda := 1/(1.79e-2 + 4.98e-5*min(max(state.T, 0), 1700));
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  protected
    Real t=state.T/1000;
  algorithm
    cp := (A + B*t + C*t^2 + D*t^3 + E/t^2)/MM_const;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Boron carbide, a ceramic neutron absorber for control rods and shields. <code>T</code> in K, <code>t = T/1000</code>:</p>
<ul>
<li><code>d = 2520</code> kg/m3 [PNNL2006]</li>
<li><code>cp = (95.99853 + 23.16513*t - 0.409604*t^2 + 0.081414*t^3 - 4.395208/t^2)/0.055255</code> J/(kg.K) [NIST]</li>
<li><code>lambda = 1/(1.79e-2 + 4.98e-5*T)</code> W/(m.K), constant from 1700 K [MATPRO, Eqs. 8-8 and 8-9]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For natural boron, dense and not irradiated. Pores and irradiation lower the conductivity strongly: the source states a standard deviation of 50 %.</li>
<li>The conductivity was measured at a density of 2400 kg/m3, from 500 to 1100 K.</li>
<li>The heat capacity is stated from 298 K. The thermal expansion, about 0.5 % in length at 1200 K, is not included in the density.</li>
<li><code>T_max</code> is 2700 K, just below the melting point.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[NIST] Chase, M. W. <i>NIST-JANAF Thermochemical Tables</i>, 4th ed., 1998. Coefficients from the NIST Chemistry WebBook.</p>
<p>[MATPRO] <i>SCDAP/RELAP5/MOD3.1 Code Manual, Volume 4: MATPRO</i>. NUREG/CR-6150, 1995, Section 8.3.2.</p>
<p>[PNNL2006] <i>Compendium of Material Composition Data for Radiation Transport Modeling</i>. PNNL-15870, Pacific Northwest National Laboratory, 2006.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/B4C.html\">Pure metals, graphite, ceramics, insulation and gap materials</a> (web page).</p>
</html>"));
end B4C;
