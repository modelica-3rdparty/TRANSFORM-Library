within TRANSFORM.Media.Solids;
package UN "UN: Uranium Mononitride"
  //Uses data from the series of papers by Hayes, Thomas and Peddicord
  //10.1016/0022-3115(90)90374-V
  //10.1016/0022-3115(90)90374-W
  //10.1016/0022-3115(90)90374-X
  //10.1016/0022-3115(90)90374-Y
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="UN",
    T_min=Modelica.Units.Conversions.from_degC(-273),
    T_max=3170,
    MM_const=0.252,
    use_constantDensity=true,
    T_density=1000);
    constant Real theta(unit="K") = 365.7;
    constant Real porosity = 0;
    constant Real h0 = (51.14*theta)/(exp(theta/T_reference)-1)+4.746e-3*T_reference^2+1.4609e7*exp(-18081/T_reference)
      "Integral of the heat capacity at T_reference in J/mol";

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + ((51.14*theta)/(exp(theta/state.T)-1)+4.746e-3*state.T^2+1.4609e7*exp(-18081/state.T)-h0)/MM_const;
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  protected
    Temperature T = if use_constantDensity then T_density else state.T;
  algorithm
    //d := 14090;//density at 1000 K from below equation
    d:= (14.42-2.779e-4*T-4.897e-8*T^2)*1000;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := min(1.864*exp(-2.14*porosity)*state.T^0.361,29.5);
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := (51.14*(theta/state.T)^2*exp(theta/state.T)/(exp(theta/state.T)-1)^2+9.491e-3*state.T+2.6415e11/state.T^2*exp(-18081/state.T))/MM_const;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Uranium mononitride, a nuclear fuel. With <code>T</code> in K, <code>theta = 365.7</code> K and <code>x = theta/T</code>:</p>
<ul>
<li><code>d = (14.42 - 2.779e-4*T - 4.897e-8*T^2)*1000</code> kg/m3 [IAEA2008, Eq. 2.70]</li>
<li><code>cp = (51.14*x^2*exp(x)/(exp(x) - 1)^2 + 9.491e-3*T + 2.6415e11/T^2*exp(-18081/T))/MM</code> J/(kg.K) [IAEA2008, Eq. 2.72]</li>
<li><code>lambda = 1.864*exp(-2.14*porosity)*T^0.361</code> W/(m.K), at most 29.5 [IAEA2008, Eq. 2.74]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>By default the density is constant, its value at <code>T_density = 1000</code> K; set <code>use_constantDensity = false</code> for the formula.</li>
<li>Density and heat capacity are stated for 298 to 2523 K, the conductivity for 273 to 2300 K.</li>
<li>The density is that of solid UN: <code>porosity</code> lowers only the conductivity.</li>
<li>The limit of 29.5 W/(m.K) acts above about 2100 K for dense fuel.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end UN;
