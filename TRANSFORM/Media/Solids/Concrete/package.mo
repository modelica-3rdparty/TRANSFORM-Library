within TRANSFORM.Media.Solids;
package Concrete "Dense concrete with siliceous aggregate"
  extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(
    mediumName="Concrete",
    T_min=273.15,
    T_max=1273.15);

  redeclare replaceable function extends specificEnthalpy
    "Specific enthalpy"
  protected
    Real t[2]={state.T,T_reference} .- 273.15 "Temperature and reference temperature in degC";
    SI.SpecificEnthalpy H[2] "Integral of the heat capacity below, at both";
  algorithm
    for i in 1:2 loop
      H[i] := 900*t[i] + 0.5*(max(t[i] - 100, 0)^2 - max(t[i] - 200, 0)^2) + 0.25*(max(t[i] - 200, 0)^2 - max(t[i] - 400, 0)^2);
    end for;
    h := h_reference + H[1] - H[2];
  end specificEnthalpy;

  redeclare replaceable function extends density
    "Density"
  algorithm
    d := 2300;
  end density;

  redeclare replaceable function extends thermalConductivity
    "Thermal conductivity"
  algorithm
    lambda := 0.85*(2 - 0.0011*(state.T - 273.15));
  end thermalConductivity;

  redeclare replaceable function extends specificHeatCapacityCp
    "Specific heat capacity"
  protected
    Real t=state.T - 273.15 "Temperature in degC";
  algorithm
    // 900 up to 100 degC, 1000 at 200 degC, 1100 from 400 degC, straight lines between
    cp := 900 + max(t - 100, 0) - max(t - 200, 0) + 0.5*(max(t - 200, 0) - max(t - 400, 0));
  end specificHeatCapacityCp;
  annotation (Documentation(info="<html>
<p>Dense concrete with siliceous aggregate (quartz gravel and sand), for structures and shields. <code>t</code> in &deg;C:</p>
<ul>
<li><code>d = 2300</code> kg/m3 [PNNL2006, ordinary concrete]</li>
<li><code>cp</code> is 900 J/(kg.K) up to 100 &deg;C, 1000 at 200 &deg;C and 1100 from 400 &deg;C, with straight lines between [NRC2010, Eqs. 2.118 to 2.121]</li>
<li><code>lambda = 0.85*(2 - 0.0011*t)</code> W/(m.K) [NRC2010, Eq. 2.87, high-strength concrete with siliceous aggregate]</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The source prints Eq. 2.120, the heat capacity from 200 to 400 &deg;C, with 900 instead of 1000. It would then jump at 200 &deg;C; 1000 joins the equations on both sides.</li>
<li>Properties of concrete depend on the aggregate, the water content and the age. Measured conductivities of siliceous concrete scatter by about 0.2 W/(m.K) around the mean. For a known concrete, extend this package and give its functions anew.</li>
<li>For dry concrete. The heat that evaporates its water, mostly between 100 and 200 &deg;C, is not included, and neither is the mass that it loses when heated, up to 12 % at 1200 &deg;C.</li>
<li>The formulas are stated from 20 to 1000 &deg;C.</li>
<li>Enthalpy: integral of the heat capacity, zero at <code>T_reference</code>, 25 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[NRC2010] Naus, D. J. <i>A Compilation of Elevated Temperature Concrete Material Property Data and Information for Use in Assessments of Nuclear Power Plant Reinforced Concrete Structures</i>. NUREG/CR-7031, 2010.</p>
<p>[PNNL2006] <i>Compendium of Material Composition Data for Radiation Transport Modeling</i>. PNNL-15870, Pacific Northwest National Laboratory, 2006.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Solids/Concrete.html\">Pure metals, graphite, ceramics, insulation and gap materials</a> (web page).</p>
</html>"));
end Concrete;
