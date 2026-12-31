within TRANSFORM.Media.Solids;
package UZr "Uranium-zirconium alloy, a metal fuel, with 10 % zirconium by mass unless X_Zr is changed"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="UZr",
    T_min=273.15,
    T_max=1500,
    Ts_event={T_trans - dT_trans,T_trans,T_trans + dT_trans},
    MM_const=1/(X_Zr/MM_Zr + (1 - X_Zr)/MM_U));
  constant SI.MassFraction X_Zr=0.1 "Mass fraction of zirconium; the rest is uranium";
  constant SI.MolarMass MM_U=0.23803 "Molar mass of uranium";
  constant SI.MolarMass MM_Zr=0.091224 "Molar mass of zirconium";
  constant SI.MoleFraction x_Zr=X_Zr*MM_const/MM_Zr "Mole fraction of zirconium";
  constant Real A=7.9274 "Molar heat capacity below T_trans: A + B*T + C/T^2 [J/(mol.K)]";
  constant Real B=0.041734;
  constant Real C=5.6967e5;
  constant SI.MolarHeatCapacity cp_gamma=35.2 "Molar heat capacity above T_trans";
  constant SI.Temperature T_trans=970 "Middle of the changes of structure";
  constant SI.TemperatureDifference dT_trans=30 "The changes of structure are spread over dT_trans to both sides of T_trans";
  constant SI.SpecificEnthalpy dh_trans=20e3 "Heat of the changes of structure";
  constant SI.SpecificEnthalpy h_trans=(A*(T_trans - T_reference) + B/2*(T_trans^2 - T_reference^2) - C*(1/T_trans - 1/T_reference))/MM_const + dh_trans
    "Enthalpy above T_reference of the structure stable above T_trans, at T_trans";

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    assert(X_Zr >= 0 and X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    h := h_reference + TRANSFORM.Math.spliceTanh(
      h_trans + cp_gamma/MM_const*(state.T - T_trans),
      (A*(state.T - T_reference) + B/2*(state.T^2 - T_reference^2) - C*(1/state.T - 1/T_reference))/MM_const,
      state.T - T_trans,
      dT_trans);
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  protected
    Temperature T=if use_constantDensity then T_density else state.T;
    Temperature T_f=min(T, 900) "The formula ends at 900 K; above, the expansion goes on with its slope there";
    Real eps "Thermal expansion in length from 293 K";
  algorithm
    assert(X_Zr >= 0 and X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    eps := 0.01*(-0.424 + 1.658e-3*T_f - 1.052e-6*T_f^2 + 1.115e-9*T_f^3) + 2.474e-5*(T - T_f);
    d := 1/(X_Zr/6520 + (1 - X_Zr)/19050)/(1 + eps)^3;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    assert(X_Zr >= 0 and X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    // max(state.T, 0): the value at 0 K is held below it (see SS316).
    lambda := 16.309 + 0.02713*max(state.T, 0) - 46.27*x_Zr + 22.985*x_Zr^2;
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    assert(X_Zr >= 0 and X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    // The slope of specificEnthalpy, with the heat of the changes of structure
    cp := TRANSFORM.Math.spliceTanh_der(
      h_trans + cp_gamma/MM_const*(state.T - T_trans),
      (A*(state.T - T_reference) + B/2*(state.T^2 - T_reference^2) - C*(1/state.T - 1/T_reference))/MM_const,
      state.T - T_trans,
      dT_trans,
      cp_gamma/MM_const,
      (A + B*state.T + C/state.T^2)/MM_const,
      1);
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Uranium-zirconium alloy, a metal fuel for fast reactors. By default U-10Zr: 10 % zirconium by mass. For another content, for example 6 %:</p>
<pre>package U6Zr = TRANSFORM.Media.Solids.UZr(mediumName=\"U6Zr\", X_Zr=0.06);</pre>
<p><code>T</code> in K, <code>x</code> the mole fraction of zirconium (0.225 for U-10Zr), <code>MM</code> the molar mass of the alloy in kg/mol:</p>
<ul>
<li><code>d = d0/(1 + eps)^3</code> with <code>1/d0 = X_Zr/6520 + (1 - X_Zr)/19050</code> and the expansion in length <code>eps = 0.01*(-0.424 + 1.658e-3*T - 1.052e-6*T^2 + 1.115e-9*T^3)</code> [INL2018, Eqs. 8 and 28]</li>
<li><code>cp = (7.9274 + 0.041734*T + 5.6967e5/T^2)/MM</code> J/(kg.K) up to 940 K [INL2018, Eq. 18] and <code>35.2/MM</code> from 1000 K [Takahashi1989]</li>
<li><code>lambda = 16.309 + 0.02713*T - 46.27*x + 22.985*x^2</code> W/(m.K) [INL2018, Eq. 39]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For <code>X_Zr</code> up to 0.2. The expansion is that of U-10Zr.</li>
<li>For fuel that has not been irradiated and has no pores. As cast, U-10Zr has 15500 to 16000 kg/m3.</li>
<li>Heat capacity: measured with 9 % zirconium from 289 to 852 K, taken per mole for other contents. Published values differ by up to 30 %.</li>
<li>Between 940 and 1000 K the alloy changes its crystal structure in several steps. The heat this takes, 20 kJ/kg, is spread over this range, in the enthalpy and in the heat capacity. A first step can begin below 900 K. Measured values for U-10Zr go from 16 to 24 kJ/kg for all steps together.</li>
<li>The conductivity is stated up to 1173 K, the expansion up to 900 K. Above, both go on in a straight line.</li>
<li>U-10Zr begins to melt at about 1520 K; <code>T_max</code> is 1500 K. With less zirconium it melts earlier, uranium at 1408 K.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C, which must lie below the change of structure.</li>
</ul>
<h4>References</h4>
<p>[INL2018] Janney, D. E. <i>Metallic Fuels Handbook, Parts 1 and 2</i>. INL/EXT-15-36520 Rev. 3, Idaho National Laboratory, 2018.</p>
<p>[Takahashi1989] Takahashi, Y. et al. Heat capacities of uranium-zirconium alloys from 300 to 1100 K. <i>Journal of Nuclear Materials</i> 167, 1989, 147-151.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/UZr.html\">Nuclear fuels, cladding and zirconium hydride</a> (web page).</p>
</html>"));
end UZr;
