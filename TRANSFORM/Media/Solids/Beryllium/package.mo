within TRANSFORM.Media.Solids;
package Beryllium "Pure natural Beryllium"
//cp from Chase, M.W., Jr., NIST-JANAF Themochemical Tables, Fourth Edition, J. Phys. Chem. Ref. Data, Monograph 9, 1998, 1-1951.
//https://webbook.nist.gov/cgi/cbook.cgi?ID=C7440417&Units=SI&Mask=2#Thermo-Condensed
//lambda from IAEA-THPH (2008), Eq. 4.9
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Beryllium",
    T_min=250,
    T_max=1560,
    MM_const=0.009012182);
  constant Modelica.Units.SI.Temperature trans=1527;
  // Not wider: beryllium melts at 1560 K, 33 K above trans, and has taken up all heat of the change of structure there
  constant Modelica.Units.SI.TemperatureDifference dT_trans=33 "The change of structure is spread over dT_trans to both sides of trans";
    constant Real A[2] = { 21.20694,  30.00037};
    constant Real B[2] = {  5.688190, -0.000396};
    constant Real C[2] = {  0.968019,  0.000169};
    constant Real D[2] = { -0.001749, -0.000026};
    constant Real E[2] = { -0.587526, -0.000105};
    constant Real F[2] = { -8.554858, -6.970377};
    constant Real G[2] = { 30.06007,  40.76178};
    constant Real H[2] = {  0.000000,  0.000000};

  redeclare replaceable model extends BaseProperties
    "Base properties; the solver stops where the change of structure begins, in its middle and where it ends"
    Integer region=if T < trans - dT_trans then 1 elseif T < trans then 2 elseif T < trans + dT_trans then 3 else 4
      "1: below the change of structure, 2: first half, 3: second half, 4: above. Without it a long time step passes over the change and its heat is lost";
  end BaseProperties;

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  protected
            Real t = state.T/1000;
            SI.SpecificEnthalpy h_lo, h_hi;
  algorithm
    h_lo := A[1]*t+B[1]/2*t^2+C[1]/3*t^3+D[1]/4*t^4-E[1]/t+F[1]-H[1];
    h_hi := A[2]*t+B[2]/2*t^2+C[2]/3*t^3+D[2]/4*t^4-E[2]/t+F[2]-H[2];
    h := h_reference + TRANSFORM.Math.spliceTanh(h_hi,h_lo,state.T-trans,dT_trans)*1000/MM_const; // h_lo and h_hi are in kJ/mol
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  algorithm
    d := 1850;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): the value at 0 K is held below it (see SS316).
    lambda := 202.5 - 0.1723*max(state.T, 0) + 5.467e-5*max(state.T, 0)^2;
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  protected
            Real t = state.T/1000;
            Real h_lo, h_hi "J/mol";
            SI.MolarHeatCapacity cp_lo, cp_hi;
  algorithm
    h_lo := (A[1]*t+B[1]/2*t^2+C[1]/3*t^3+D[1]/4*t^4-E[1]/t+F[1]-H[1])*1000;
    h_hi := (A[2]*t+B[2]/2*t^2+C[2]/3*t^3+D[2]/4*t^4-E[2]/t+F[2]-H[2])*1000;
    cp_lo :=A[1] + B[1]*t + C[1]*t^2 + D[1]*t^3 + E[1]/t^2;
    cp_hi :=A[2] + B[2]*t + C[2]*t^2 + D[2]*t^3 + E[2]/t^2;
    // The slope of specificEnthalpy, with the heat of the change of structure
    cp := TRANSFORM.Math.spliceTanh_der(h_hi,h_lo,state.T-trans,dT_trans,cp_hi,cp_lo,1)/MM_const;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Solid beryllium. With <code>t = T/1000</code>, <code>T</code> in K, and the constants <code>A</code> to <code>F</code> of the package:</p>
<ul>
<li><code>d = 1850</code> kg/m3</li>
<li><code>cp = (A + B*t + C*t^2 + D*t^3 + E/t^2)/MM</code> [NIST]</li>
<li><code>h = 1000*(A*t + B*t^2/2 + C*t^3/3 + D*t^4/4 - E/t + F)/MM</code> J/kg [NIST]</li>
<li><code>lambda = 202.5 - 0.1723*T + 5.467e-5*T^2</code> W/(m.K), <code>T</code> in K [IAEA2008, Eq. 4.9]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Valid from 250 K. The heat capacity is stated from 298 K; at 200 K the formula is 23 % low, and below 165 K it is negative.</li>
<li>Conductivity: for hot-pressed beryllium after 1000 h at 1300 K. It depends on the grade: at 300 K the source gives 156 W/(m.K) for this one, 182 for hot-pressed beryllium without this treatment, 200 for annealed beryllium of high purity and 97 for cold-pressed beryllium [IAEA2008, Table 4.12].</li>
<li>At 1527 K beryllium changes its crystal structure. The heat this takes, 760 kJ/kg, is spread over 33 K to both sides of it, in the enthalpy and in the heat capacity, which rises to 21500 J/(kg.K) there. At 1560 K, where beryllium melts, all of it is taken up.</li>
<li>Enthalpy: zero at 298.15 K, the integral of the heat capacity.</li>
</ul>
<h4>References</h4>
<p>[NIST] <i>NIST Chemistry WebBook, SRD 69: Beryllium, condensed phase thermochemistry data</i>, from the NIST-JANAF tables. https://webbook.nist.gov</p>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/Beryllium.html\">Pure metals, graphite, ceramics, insulation and gap materials</a> (web page).</p>
</html>"));
end Beryllium;
