within TRANSFORM.Media.Fluids.Helium;
package Helium_ph "Helium from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="Helium_ph",
    substanceNames={"helium"},
    SpecificEnthalpy(start=h_default, nominal=5.0e4),
    Density(start=10, nominal=100),
    AbsolutePressure(start=p_default, nominal=1e5),
    Temperature(start=T_default, nominal=10),
    fluidConstants=heliumConstants,
    h_default=1527750,
    p_critical=228322.7892147868,
    T_critical=5.195300013635951,
    p_min=0.1e5,
    p_max=400e5,
    h_max=10.4e6,
    sigma_a={0.0004656, 0.001889, -0.002006},
    sigma_n={1.04, 2.468, 2.661});

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] heliumConstants(
    each chemicalFormula="He",
    each structureFormula="He",
    each iupacName="helium",
    each casRegistryNumber="7440-59-7",
    each molarMass=0.004002602,
    each criticalMolarVolume=0.004002602/69.585,
    each triplePointTemperature=2.1768,
    each triplePointPressure=5039.330380576782,
    each meltingPoint=2.1768,
    each normalBoilingPoint=4.2238,
    each acentricFactor=-0.38354,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=0,
    each hasCriticalData=true) "Constants of the fluid";

  redeclare pure function extends props_ph "All properties from pressure and specific enthalpy"
  external "C" TRANSFORM_Helium_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  redeclare pure function extends sat_p "Properties of boiling liquid and saturated vapor from pressure"
  external "C" TRANSFORM_Helium_sat(p, y)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  redeclare pure function extends find_h_pT "Specific enthalpy from pressure and temperature"
  external "C" h = TRANSFORM_Helium_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_pT;

  redeclare pure function extends find_h_ps "Specific enthalpy from pressure and specific entropy"
  external "C" h = TRANSFORM_Helium_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_ps;

  redeclare pure function extends find_p_T "Boiling pressure from temperature"
  external "C" p = TRANSFORM_Helium_psat(T)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end find_p_T;

  redeclare pure function extends find_p_dT "Pressure from density and temperature"
  external "C" p = TRANSFORM_Helium_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end find_p_dT;

  redeclare pure function extends find_h_dT "Specific enthalpy from density and temperature"
  external "C" h = TRANSFORM_Helium_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Helium.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_dT;

  annotation (Documentation(info="<html>
<p>Helium-4 as gas, liquid, mixture of both and above the critical point (5.195 K, 2.28 bar). The properties come from tables that are part of this library: no other library or program is needed.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>0.1 to 400 bar.</td></tr>
<tr><td>Temperature</td><td>From 2.2 K, a little above the temperature at which helium becomes superfluid, or from the melting line (8.2 K at 400 bar) to specific enthalpies of 10.4 MJ/kg, about 2000 K. The equations for viscosity and conductivity are made for up to 1500 K.</td></tr>
</table>
<p>The run stops with a message outside this range.</p>
<ul>
<li>The variable phase of a state is 0, not known, so that boiling starts no event. With <code>smoothModel = false</code> it is 1 or 2.</li>
<li>Within 0.005&nbsp;% of the critical pressure, density and temperature at a given specific enthalpy change in a straight line with the pressure. At the critical point itself heat capacity, conductivity and velocity of sound are not exact; the conductivity ends at 1 W/(m.K) there.</li>
<li>Next to the line where boiling starts and to that where it ends, over 10 J/kg or less, the kinks of temperature and density are rounded, so that a solver can pass them without an event. The density changes by 0.05 % at most and the temperature by 0.003 K.</li>
<li>In OpenModelica a <code>constant</code>, a parameter that fixes the structure of a model, or a state from fixed numbers, as in <code>setState_pT(5e5, 300)</code>, cannot be calculated with this medium: it cannot call C code while it translates. A state from parameters, as in <code>setState_pT(p, T)</code>, can.</li>
<li>In a mixture of liquid and vapor the heat capacity at constant pressure is the mean of both, weighted by mass. The heat capacity at constant volume, the expansion coefficient and the isothermal compressibility return 0 there.</li>
</ul>
<h4>Implementation</h4>
<p>The tables are part of the C code of the medium, so that a compiled model needs no file. They hold cubic splines for temperature, density, entropy, viscosity and thermal conductivity as functions of pressure and specific enthalpy. The lines of the grid follow the boiling line and meet at the critical point, so that no spline crosses the boiling line. All derivatives come from the same splines, so that the mass and energy of a volume fit to its density.</p>
<p>Specific enthalpy is 0 for boiling liquid at 1 atm.</p>
<h4>References</h4>
<p>The tables are made with the script <code>Resources/python/make_fluid_tables.py</code> from CoolProp, which uses:</p>
<ul>
<li>Equation of state: D. O. Ortiz-Vega, K. R. Hall, J. C. Holste, A. H. Harvey, E. W. Lemmon, NIST IR 8474 (2023).</li>
<li>Viscosity: V. D. Arp, R. D. McCarty, D. G. Friend, NIST Technical Note 1334, revised (1998).</li>
<li>Thermal conductivity: B. A. Hands, V. D. Arp, Cryogenics 21 (1981) 697-703.</li>
<li>Surface tension: A. Mulero, I. Cachadi&ntilde;a, M. I. Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
<p>Two parts of the equations of CoolProp 8.2 are replaced: the change between two formulas of the viscosity between 100 and 110 K, and the term of the conductivity next to the critical point. With them the values are those of the NIST Chemistry WebBook.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/Helium/Helium_ph.html\">Carbon dioxide, helium, nitrogen and hydrogen from tables</a> (web page).</p>
</html>"));
end Helium_ph;
