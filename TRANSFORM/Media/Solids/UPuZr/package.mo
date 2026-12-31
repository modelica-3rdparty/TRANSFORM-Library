within TRANSFORM.Media.Solids;
package UPuZr "Uranium-plutonium-zirconium alloy, a metal fuel, with 15 % plutonium and 10 % zirconium by mass unless X_Pu and X_Zr are changed"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="UPuZr",
    T_min=273.15,
    T_max=1373.15,
    Ts_event={T_trans - dT_trans,T_trans,T_trans + dT_trans},
    MM_const=1/(X_Pu/MM_Pu + X_Zr/MM_Zr + (1 - X_Pu - X_Zr)/MM_U));
  constant SI.MassFraction X_Pu=0.15 "Mass fraction of plutonium";
  constant SI.MassFraction X_Zr=0.1 "Mass fraction of zirconium; the rest is uranium";
  constant SI.MolarMass MM_U=0.23803 "Molar mass of uranium";
  constant SI.MolarMass MM_Pu=0.23905 "Molar mass of plutonium";
  constant SI.MolarMass MM_Zr=0.091224 "Molar mass of zirconium";
  constant SI.Temperature T_trans=898.15 "Middle of the changes of structure";
  constant SI.TemperatureDifference dT_trans=25 "The changes of structure are spread over dT_trans to both sides of T_trans";
  constant Real k[3]={17.5*((1 - 2.23*X_Zr)/(1 + 1.61*X_Zr) - 2.62*X_Pu),0.0154*((1 + 0.061*X_Zr)/(1 + 1.61*X_Zr) + 0.9*X_Pu),9.38e-6*(1 - 2.7*X_Pu)}
    "Conductivity k[1] + k[2]*T + k[3]*T^2 [W/(m.K)]";

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  protected
    Real t=state.T - 273.15 "Temperature in degC";
    Real t_ref=T_reference - 273.15 "Reference temperature in degC";
  algorithm
    assert(X_Pu >= 0 and X_Zr >= 0 and X_Pu + X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    h := h_reference + TRANSFORM.Math.spliceTanh(
      2.91 + 0.00379*t + 3.12e-6*t^2 - 0.00636*(t_ref - 25) - 3.18e-6*(t_ref^2 - 625),
      0.00636*(t - t_ref) + 3.18e-6*(t^2 - t_ref^2),
      state.T - T_trans,
      dT_trans)*4184/MM_const; // The two formulas are in kcal/mol
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  protected
    Temperature T=if use_constantDensity then T_density else state.T;
    Real eps "Thermal expansion in length from 20 degC";
  algorithm
    assert(X_Pu >= 0 and X_Zr >= 0 and X_Pu + X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    eps := TRANSFORM.Math.spliceTanh(
      17.5e-6*(T_trans - dT_trans - 293.15) + 0.005 + 20.1e-6*(T - T_trans - dT_trans),
      17.5e-6*(T - 293.15),
      T - T_trans,
      dT_trans);
    d := 1/(X_Pu/19840 + X_Zr/6520 + (1 - X_Pu - X_Zr)/19050)/(1 + eps)^3;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    assert(X_Pu >= 0 and X_Zr >= 0 and X_Pu + X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    // max(state.T, 0): the value at 0 K is held below it (see SS316).
    lambda := k[1] + k[2]*max(state.T, 0) + k[3]*max(state.T, 0)^2;
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  protected
    Real t=state.T - 273.15 "Temperature in degC";
    Real t_ref=T_reference - 273.15 "Reference temperature in degC";
  algorithm
    assert(X_Pu >= 0 and X_Zr >= 0 and X_Pu + X_Zr <= 1, "The mass fractions must not be negative or above 1: X_Zr = 0.1 means 10 %");
    // The slope of specificEnthalpy, with the heat of the changes of structure
    cp := TRANSFORM.Math.spliceTanh_der(
      2.91 + 0.00379*t + 3.12e-6*t^2 - 0.00636*(t_ref - 25) - 3.18e-6*(t_ref^2 - 625),
      0.00636*(t - t_ref) + 3.18e-6*(t^2 - t_ref^2),
      state.T - T_trans,
      dT_trans,
      0.00379 + 6.24e-6*t,
      0.00636 + 6.36e-6*t,
      1)*4184/MM_const;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Uranium-plutonium-zirconium alloy, a metal fuel for fast reactors. By default U-15Pu-10Zr: 15 % plutonium and 10 % zirconium by mass. For another content, for example 20 % plutonium:</p>
<pre>package U20Pu10Zr = TRANSFORM.Media.Solids.UPuZr(mediumName=\"U20Pu10Zr\", X_Pu=0.2);</pre>
<p><code>T</code> in K, <code>t</code> in &deg;C, <code>MM</code> the molar mass of the alloy in kg/mol:</p>
<ul>
<li><code>d = d0/(1 + eps)^3</code> with <code>1/d0 = X_Pu/19840 + X_Zr/6520 + (1 - X_Pu - X_Zr)/19050</code>. The expansion in length <code>eps</code> is <code>17.5e-6*(t - 20)</code> up to 600 &deg;C and rises by <code>20.1e-6</code> per K from 650 &deg;C. Between these temperatures the length grows by 0.5 % [INL2018, Sections 2.4.1.4.1 to 2.4.1.4.3]</li>
<li><code>cp = 4.184*(6.36 + 0.00636*t)/MM</code> J/(kg.K) up to 600 &deg;C and <code>4.184*(3.79 + 0.00624*t)/MM</code> from 650 &deg;C [INL2018, Eqs. 51 and 52]</li>
<li><code>lambda = 17.5*((1 - 2.23*X_Zr)/(1 + 1.61*X_Zr) - 2.62*X_Pu) + 0.0154*((1 + 0.061*X_Zr)/(1 + 1.61*X_Zr) + 0.9*X_Pu)*T + 9.38e-6*(1 - 2.7*X_Pu)*T^2</code> W/(m.K) [SAS4A, Eq. A10.2-1]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For 11 to 20 % plutonium and 6 to 15 % zirconium by mass. Far outside, for example with 25 % of both, the conductivity becomes negative at room temperature. Without plutonium use <a href=\"modelica://TRANSFORM.Media.Solids.UZr\">UZr</a>.</li>
<li>For fuel that has not been irradiated and has no pores. As cast, U-15Pu-10Zr has 15700 to 16000 kg/m3.</li>
<li>Heat capacity: measured with 15 % plutonium and 10 % zirconium, taken per mole for other contents. A later measurement with 20 % plutonium is 18 % lower at 550 &deg;C.</li>
<li>Between 600 and 650 &deg;C the alloy changes its crystal structure. The enthalpy rises by 39 kJ/kg over this range, of which the change itself takes about 30. It is spread over the range, in the enthalpy and in the heat capacity. Later measurements of similar alloys give 28 to 36 kJ/kg for the change.</li>
<li>Conductivity: from 200 &deg;C within 12 % of measured values for 15 to 18 % plutonium and 6 to 12 % zirconium. At 100 &deg;C, and with 14 % zirconium, the difference reaches 20 %.</li>
<li><code>T_max</code> is 1100 &deg;C; U-15Pu-10Zr begins to melt at about 1106 &deg;C [SAS4A].</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C, which must lie below the change of structure.</li>
</ul>
<h4>References</h4>
<p>[INL2018] Janney, D. E. <i>Metallic Fuels Handbook, Parts 1 and 2</i>. INL/EXT-15-36520 Rev. 3, Idaho National Laboratory, 2018.</p>
<p>[SAS4A] <i>The SAS4A/SASSYS-1 Safety Analysis Code System, Version 5.5</i>, Chapter 10. Argonne National Laboratory. The conductivity is that of the Metallic Fuels Handbook of 1988.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/UPuZr.html\">Nuclear fuels, cladding and zirconium hydride</a> (web page).</p>
</html>"));
end UPuZr;
