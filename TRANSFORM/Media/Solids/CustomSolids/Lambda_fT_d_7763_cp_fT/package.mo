within TRANSFORM.Media.Solids.CustomSolids;
package Lambda_fT_d_7763_cp_fT "Custom: lambda = f(T) | d = 7763 | cp = f(T)"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="GenericSolid",
    T_min=0,
    T_max=1e6);

  redeclare model extends BaseProperties
    "Base properties of T dependent medium"
  equation
    assert(T < 76.813/0.0469, "The thermal conductivity of Lambda_fT_d_7763_cp_fT is zero or negative above 1638 K: heat would flow from cold to hot. Choose another material.",
      AssertionLevel.warning);
  end BaseProperties;

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 0.3986*(state.T^2 - T_reference^2)/2 + 341.74*(state.T - T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 7763;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    // Source and valid range unknown (in TRANSFORM since its first release; T_max = 1e6 sets no
    // limit). The line reaches zero at 1638 K and is negative above it: check the range before
    // using this material well above room temperature.
    lambda := -0.0469*state.T + 76.813;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
  algorithm
    cp := 0.3986*state.T + 341.74;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Solid with constant density and with conductivity and heat capacity that change linearly with temperature. <code>T</code> in K:</p>
<ul>
<li><code>d = 7763</code> kg/m3</li>
<li><code>cp = 341.74 + 0.3986*T</code> J/(kg.K)</li>
<li><code>lambda = 76.813 - 0.0469*T</code> W/(m.K)</li>
</ul>
<p>The material and the range are not known. The conductivity reaches zero at 1638 K and is negative above, which a warning says: use the material well below that temperature.</p>
</html>"));
end Lambda_fT_d_7763_cp_fT;
