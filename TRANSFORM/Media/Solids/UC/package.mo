within TRANSFORM.Media.Solids;
package UC "Uranium Carbide"
 // 1.P. L. KIRILLOV, “Thermophysical Properties of Materials for Nuclear Engineering,” UDK 621.039.53/54 (031), Institute for Hat and Mass Transfer in Nuclear Power Plants (2006).
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="UC",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(3000));
    constant Real porosity = 0 "Porosity of solid (i.e., 0 = completely solid)";

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + (0.2397*(state.T-T_reference) - 5.068e-6*(state.T^2-T_reference^2)/2 + 1.7604e-8*(state.T^3-T_reference^3)/3 + 3488.1*(1/state.T - 1/T_reference))*1000;
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
  d := 13500*(1-2.13e-5*T - 2.04e-8*T^2);
  // There is confusion in literature about units and best equation. See options below. Default is d2 as it is most conservative from a safety point of view.
  //   d1 = Eq. 2.79 (pg. 54)
  //   d1 := 13630*(1-3.117e-5*T - 3.51e-9*T^2);
  //   d1_degC := 13630*(1-3.117e-5*T_degC - 3.51e-9*T_degC^2);
  //
  //   d1 = Eq. 2.80 (pg. 54)
  //   d2 := 13500*(1-2.13e-5*T - 2.04e-8*T^2);
  //   d2_degC := 13500*(1-2.13e-5*T_degC - 2.04e-8*T_degC^2);
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  protected
  Real T_degC = state.T - 273.15;
  algorithm
  lambda :=TRANSFORM.Math.spliceTanh(
    20.2 + 1.48e-3*T_degC,
    21.7 - 3.04e-3*T_degC + 3.61e-6*T_degC^2,
    T_degC-700,
    10)*(1-porosity)/(1+porosity);
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
  cp :=(0.2397 - 5.068e-6*state.T + 1.7604e-8*state.T^2 - 3488.1/state.T^2)*1000;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Uranium carbide, a nuclear fuel. <code>T</code> in K, <code>t</code> in &deg;C:</p>
<ul>
<li><code>d = 13500*(1 - 2.13e-5*T - 2.04e-8*T^2)</code> kg/m3 [IAEA2008, Eq. 2.80]</li>
<li><code>cp = 1000*(0.2397 - 5.068e-6*T + 1.7604e-8*T^2 - 3488.1/T^2)</code> J/(kg.K) [IAEA2008, Eq. 2.81]</li>
<li><code>lambda = (21.7 - 3.04e-3*t + 3.61e-6*t^2)*(1 - porosity)/(1 + porosity)</code> W/(m.K) up to 700 &deg;C and <code>(20.2 + 1.48e-3*t)*(1 - porosity)/(1 + porosity)</code> above [IAEA2008, Eqs. 2.83 and 2.84], joined smoothly over 10 K to both sides</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li><code>T_max</code> is 3000 &deg;C, but the carbide melts below that, between 2200 and 2530 &deg;C [IAEA2008].</li>
<li>The conductivity is stated for 50 to 2300 &deg;C.</li>
<li>The density is that of solid UC: <code>porosity</code> lowers only the conductivity.</li>
<li><code>use_constantDensity = true</code> holds the density at its value for <code>T_density</code>, by default the middle of the range, 1500 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/UC.html\">Nuclear fuels, cladding and zirconium hydride</a> (web page).</p>
</html>"));
end UC;
