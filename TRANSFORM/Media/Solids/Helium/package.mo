within TRANSFORM.Media.Solids;
package Helium "Helium: pseudo-Helium gas/solid"
  /*
Helium Thermal capacity, density, and specific heat.

IAEA. Thermophysical Properties of Materials for Nuclear Engineering:
A Tutorial and Collection of Data. IAEA-THPH. ISBN 978-92-0-106508-7. 2008

Taken at pressure = 1e5 Pa
k => regression from pg 57 table (units in table are wrong, off by 1000), T in K
rho => ideal gas, equal to pg 57 table
cp => pg 56
*/
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="He",
    T_min=Modelica.Units.Conversions.from_degC(0),
    T_max=Modelica.Units.Conversions.from_degC(1500));

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 5193*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    d := 48.13/T;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // max(state.T, 0): below 0 K this fit reaches zero at -75 K, where a solver searching for a start
    // can find a false steady state with no conduction (see SS316). No value at a real
    // temperature changes.
    lambda := 0.0333 + 4.356e-4*max(state.T, 0) - 1.286e-7*max(state.T, 0)^2 + 1.924e-11*max(state.T, 0)^3;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 5193;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Helium at 1 bar as a material that does not move, for the gas in a gap between fuel and cladding. <code>T</code> in K:</p>
<ul>
<li><code>d = 48.13/T</code> kg/m3, the ideal gas</li>
<li><code>cp = 5193</code> J/(kg.K)</li>
<li><code>lambda = 0.0333 + 4.356e-4*T - 1.286e-7*T^2 + 1.924e-11*T^3</code> W/(m.K)</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Fitted to [IAEA2008, Table 3.2] from 100 to 1100 &deg;C. Outside this range the conductivity is an extrapolation; at 1500 &deg;C it is about 6 % below other data for helium.</li>
<li>At other pressures the density changes in proportion; the conductivity rises by up to 4.5 % at 10 MPa and 0 &deg;C, 3.2 % at 100 &deg;C and less above.</li>
<li>Heat goes through the gap by conduction only, without radiation, contact or a jump of temperature at the walls. Fission gases in the helium lower the conductivity and are not included.</li>
<li><code>use_constantDensity = true</code> holds the density at its value for <code>T_density</code>, by default the middle of the range, 750 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end Helium;
