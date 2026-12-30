within TRANSFORM.Media.Fluids.ParaHydrogen;
package ParaHydrogen_ph "Parahydrogen from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="ParaHydrogen_ph",
    substanceNames={"parahydrogen"},
    SpecificEnthalpy(start=h_default, nominal=5.0e5),
    Density(start=10, nominal=50),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=100),
    fluidConstants=parahydrogenConstants,
    h_default=4353925,
    p_critical=1285776.1785274085,
    T_critical=32.93785506891549,
    p_min=0.1e5,
    p_max=400e5,
    h_max=15.5e6,
    sigma_a={0.005314},
    sigma_n={1.06});

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] parahydrogenConstants(
    each chemicalFormula="H2",
    each structureFormula="[HH]",
    each iupacName="hydrogen",
    each casRegistryNumber="1333-74-0",
    each molarMass=0.00201588,
    each criticalMolarVolume=0.00201588/31.315,
    each triplePointTemperature=13.8033,
    each triplePointPressure=7041.086751499288,
    each meltingPoint=13.8033,
    each normalBoilingPoint=20.271,
    each acentricFactor=-0.219,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=0,
    each hasCriticalData=true) "Constants of the fluid";

  redeclare pure function extends props_ph "All properties from pressure and specific enthalpy"
  external "C" TRANSFORM_ParaHydrogen_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  redeclare pure function extends sat_p "Properties of boiling liquid and saturated vapor from pressure"
  external "C" TRANSFORM_ParaHydrogen_sat(p, y)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  redeclare pure function extends find_h_pT "Specific enthalpy from pressure and temperature"
  external "C" h = TRANSFORM_ParaHydrogen_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_pT;

  redeclare pure function extends find_h_ps "Specific enthalpy from pressure and specific entropy"
  external "C" h = TRANSFORM_ParaHydrogen_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_ps;

  redeclare pure function extends find_p_T "Boiling pressure from temperature"
  external "C" p = TRANSFORM_ParaHydrogen_psat(T)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end find_p_T;

  redeclare pure function extends find_p_dT "Pressure from density and temperature"
  external "C" p = TRANSFORM_ParaHydrogen_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end find_p_dT;

  redeclare pure function extends find_h_dT "Specific enthalpy from density and temperature"
  external "C" h = TRANSFORM_ParaHydrogen_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_ParaHydrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_dT;

  annotation (Documentation(info="<html>
<p>Pure parahydrogen as gas, liquid, mixture of both and above the critical point (32.94 K, 12.86 bar). Hydrogen stored as liquid is almost pure parahydrogen. When it is heated above about 30 K, part of it slowly changes to orthohydrogen, which takes up heat; this is not calculated. For hydrogen at room temperature use <a href=\"modelica://TRANSFORM.Media.Fluids.Hydrogen.Hydrogen_ph\">Hydrogen_ph</a>. The properties come from tables that are part of this library: no other library or program is needed.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>0.1 to 400 bar.</td></tr>
<tr><td>Temperature</td><td>From the melting line (13.8 K, at 400 bar 24 K) to specific enthalpies of 15.5 MJ/kg, about 1050 K. The equations are made for up to 1000 K.</td></tr>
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
<li>Equation of state: J. W. Leachman, R. T. Jacobsen, S. G. Penoncello, E. W. Lemmon, J. Phys. Chem. Ref. Data 38 (2009) 721-748.</li>
<li>Viscosity: C. D. Muzny, M. L. Huber, A. F. Kazakov, J. Chem. Eng. Data 58 (2013) 969-979 (made for normal hydrogen).</li>
<li>Thermal conductivity: M. J. Assael et al., J. Phys. Chem. Ref. Data 40 (2011) 033101.</li>
<li>Surface tension: A. Mulero, I. Cachadi&ntilde;a, M. I. Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/ParaHydrogen/ParaHydrogen_ph.html\">Carbon dioxide, helium, nitrogen and hydrogen from tables</a> (web page).</p>
</html>"));
end ParaHydrogen_ph;
