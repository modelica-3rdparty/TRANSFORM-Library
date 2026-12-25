within TRANSFORM.Media.Solids;
package YSZ "YSZ: Yttria stabilized zirconia"
  // MM_const: ZrO2, because the share of yttria is not known. 8 mol% of Y2O3 gives 0.1217 per mole of metal.
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="YSZ",
    T_min=Modelica.Units.Conversions.from_degC(-273),
    T_max=3000,
    MM_const=0.1232);

  redeclare function extends specificEnthalpy
    "Specific enthalpy"
  algorithm
    h := h_reference + 600*(state.T-T_reference);
  end specificEnthalpy;

  redeclare function extends density
    "Density"
  algorithm
    d := 6000;
  end density;

  redeclare function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 2.5;
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity"
    //Real cp0;
  algorithm
    cp := 600;
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Zirconia stabilized with yttria, a ceramic for thermal barriers. All properties are constant: <code>d = 6000</code> kg/m3, <code>cp = 600</code> J/(kg.K), <code>lambda = 2.5</code> W/(m.K).</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The source of the values and the share of yttria are not known.</li>
<li>The molar mass is that of pure <code>ZrO2</code>; yttria changes it by about 1 %.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
</html>"));
end YSZ;
