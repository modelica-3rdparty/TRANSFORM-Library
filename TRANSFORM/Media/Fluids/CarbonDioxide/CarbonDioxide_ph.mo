within TRANSFORM.Media.Fluids.CarbonDioxide;
package CarbonDioxide_ph "Carbon dioxide from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="CarbonDioxide_ph",
    substanceNames={"carbon dioxide"},
    SpecificEnthalpy(start=h_default, nominal=5.0e5),
    Density(start=10, nominal=500),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=350),
    fluidConstants=carbonDioxideConstants,
    h_default=501599.2,
    p_critical=7377298.373446752,
    T_critical=304.1282,
    p_min=0.5e5,
    p_liquid=5.3e5,
    p_max=400e5,
    h_max=1500e3,
    sigma_a={0.07863},
    sigma_n={1.254});

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] carbonDioxideConstants(
    each chemicalFormula="CO2",
    each structureFormula="O=C=O",
    each iupacName="carbon dioxide",
    each casRegistryNumber="124-38-9",
    each molarMass=0.0440098,
    each criticalMolarVolume=0.0440098/467.6,
    each triplePointTemperature=216.592,
    each triplePointPressure=517964.34344772575,
    each meltingPoint=216.592,
    each normalBoilingPoint=194.686,
    each acentricFactor=0.22394,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=0,
    each hasCriticalData=true) "Constants of the fluid";

  redeclare pure function extends props_ph "All properties from pressure and specific enthalpy"
  external "C" TRANSFORM_CarbonDioxide_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  redeclare pure function extends sat_p "Properties of boiling liquid and saturated vapor from pressure"
  external "C" TRANSFORM_CarbonDioxide_sat(p, y)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  redeclare pure function extends find_h_pT "Specific enthalpy from pressure and temperature"
  external "C" h = TRANSFORM_CarbonDioxide_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_pT;

  redeclare pure function extends find_h_ps "Specific enthalpy from pressure and specific entropy"
  external "C" h = TRANSFORM_CarbonDioxide_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_ps;

  redeclare pure function extends find_p_T "Boiling pressure from temperature"
  external "C" p = TRANSFORM_CarbonDioxide_psat(T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end find_p_T;

  redeclare pure function extends find_p_dT "Pressure from density and temperature"
  external "C" p = TRANSFORM_CarbonDioxide_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end find_p_dT;

  redeclare pure function extends find_h_dT "Specific enthalpy from density and temperature"
  external "C" h = TRANSFORM_CarbonDioxide_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_dT;

  annotation (Documentation(info="<html>
<p>Carbon dioxide as gas, liquid, mixture of both and above the critical point. The properties come from tables that are part of this library: no other library or program is needed.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>0.5 to 400 bar. Below 5.3 bar gas only, down to the temperature at which solid carbon dioxide forms (195 K at 1 bar).</td></tr>
<tr><td>Specific enthalpy</td><td>From the melting line, about 217 K, to 1500 kJ/kg, about 1187 K. The equation of state is made for temperatures up to 1100 K; above that it is extrapolated.</td></tr>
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
<p>Specific enthalpy is 200 kJ/kg and specific entropy 1 kJ/(kg.K) for boiling liquid at 0 &deg;C.</p>
<h4>References</h4>
<p>The tables are made with the script <code>Resources/python/make_fluid_tables.py</code> from CoolProp, which uses:</p>
<ul>
<li>Equation of state: R. Span, W. Wagner, J. Phys. Chem. Ref. Data 25 (1996) 1509-1596.</li>
<li>Viscosity: A. Laesecke, C. D. Muzny, J. Phys. Chem. Ref. Data 46 (2017) 013107.</li>
<li>Thermal conductivity: M. L. Huber et al., J. Phys. Chem. Ref. Data 45 (2016) 013102.</li>
<li>Surface tension: A. Mulero, I. Cachadi&ntilde;a, M. I. Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/CarbonDioxide/CarbonDioxide_ph.html\">Carbon dioxide, helium, nitrogen and hydrogen from tables</a> (web page).</p>
</html>"));
end CarbonDioxide_ph;
