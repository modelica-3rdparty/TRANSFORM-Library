within TRANSFORM.Media.Solids;
package Beryllium "Pure natural Beryllium"
//cp from Chase, M.W., Jr., NIST-JANAF Themochemical Tables, Fourth Edition, J. Phys. Chem. Ref. Data, Monograph 9, 1998, 1-1951.
//https://webbook.nist.gov/cgi/cbook.cgi?ID=C7440417&Units=SI&Mask=2#Thermo-Condensed
//lambda from my imagination
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Beryllium",
    T_min=Modelica.Units.Conversions.from_degC(-273),
    T_max=1560,
    MM_const=0.009012182);
  constant Modelica.Units.SI.Temperature trans=1527;
    constant Real A[2] = { 21.20694,  30.00037};
    constant Real B[2] = {  5.688190, -0.000396};
    constant Real C[2] = {  0.968019,  0.000169};
    constant Real D[2] = { -0.001749, -0.000026};
    constant Real E[2] = { -0.587526, -0.000105};
    constant Real F[2] = { -8.554858, -6.970377};
    constant Real G[2] = { 30.06007,  40.76178};
    constant Real H[2] = {  0.000000,  0.000000};

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  protected
            Real t = state.T/1000;
            SI.SpecificEnthalpy h_lo, h_hi;
  algorithm
    h_lo := A[1]*t+B[1]/2*t^2+C[1]/3*t^3+D[1]/4*t^4-E[1]/t+F[1]-H[1];
    h_hi := A[2]*t+B[2]/2*t^2+C[2]/3*t^3+D[2]/4*t^4-E[2]/t+F[2]-H[2];
    h := h_reference + TRANSFORM.Math.spliceTanh(h_hi,h_lo,state.T-trans,100)*1000/MM_const; // h_lo and h_hi are in kJ/mol
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 1850;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 120;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  protected
            Real t = state.T/1000;
            SI.SpecificHeatCapacity cp_lo, cp_hi;
  algorithm
    cp_lo :=A[1] + B[1]*t + C[1]*t^2 + D[1]*t^3 + E[1]/t^2;
    cp_hi :=A[2] + B[2]*t + C[2]*t^2 + D[2]*t^3 + E[2]/t^2;
    cp := TRANSFORM.Math.spliceTanh(cp_hi,cp_lo,state.T-trans,100)/MM_const;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Solid beryllium. With <code>t = T/1000</code>, <code>T</code> in K, and the constants <code>A</code> to <code>F</code> of the package:</p>
<ul>
<li><code>d = 1850</code> kg/m3</li>
<li><code>cp = (A + B*t + C*t^2 + D*t^3 + E/t^2)/MM</code> [NIST]</li>
<li><code>h = 1000*(A*t + B*t^2/2 + C*t^3/3 + D*t^4/4 - E/t + F)/MM</code> J/kg [NIST]</li>
<li><code>lambda = 120</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The conductivity is an estimate without a source. Measured values fall with temperature: 146 W/(m.K) at 100 &deg;C, 102 at 500 &deg;C and 72 at 1000 &deg;C [IAEA2008, Eq. 4.9].</li>
<li>The heat capacity is stated from 298 K. Below about 165 K the formula is negative, although the package starts near 0 K.</li>
<li>At 1527 K beryllium changes its crystal structure. The heat this takes, 760 kJ/kg, is spread over 100 K to both sides of it in the enthalpy; the heat capacity does not contain it.</li>
<li>Enthalpy: zero at 298.15 K, below 1427 K the integral of the heat capacity.</li>
</ul>
<h4>References</h4>
<p>[NIST] <i>NIST Chemistry WebBook, SRD 69: Beryllium, condensed phase thermochemistry data</i>, from the NIST-JANAF tables. https://webbook.nist.gov</p>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end Beryllium;
