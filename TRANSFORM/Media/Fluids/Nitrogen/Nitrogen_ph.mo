within TRANSFORM.Media.Fluids.Nitrogen;
package Nitrogen_ph "Nitrogen from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="Nitrogen_ph",
    substanceNames={"nitrogen"},
    SpecificEnthalpy(start=h_default, nominal=2.0e5),
    Density(start=10, nominal=500),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=300),
    fluidConstants=nitrogenConstants,
    h_default=304060.2,
    p_critical=3395799.999952275,
    T_critical=126.192,
    p_min=0.2e5,
    p_max=400e5,
    h_max=2.3e6,
    sigma_a={0.02898},
    sigma_n={1.246});

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] nitrogenConstants(
    each chemicalFormula="N2",
    each structureFormula="N#N",
    each iupacName="nitrogen",
    each casRegistryNumber="7727-37-9",
    each molarMass=0.02801348,
    each criticalMolarVolume=0.02801348/313.3,
    each triplePointTemperature=63.151,
    each triplePointPressure=12519.78348430944,
    each meltingPoint=63.151,
    each normalBoilingPoint=77.355,
    each acentricFactor=0.0372,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=0,
    each hasCriticalData=true) "Constants of the fluid";

  redeclare pure function extends props_ph "All properties from pressure and specific enthalpy"
  external "C" TRANSFORM_Nitrogen_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  redeclare pure function extends sat_p "Properties of boiling liquid and saturated vapor from pressure"
  external "C" TRANSFORM_Nitrogen_sat(p, y)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  redeclare pure function extends find_h_pT "Specific enthalpy from pressure and temperature"
  external "C" h = TRANSFORM_Nitrogen_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_pT;

  redeclare pure function extends find_h_ps "Specific enthalpy from pressure and specific entropy"
  external "C" h = TRANSFORM_Nitrogen_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_ps;

  redeclare pure function extends find_p_T "Boiling pressure from temperature"
  external "C" p = TRANSFORM_Nitrogen_psat(T)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end find_p_T;

  redeclare pure function extends find_p_dT "Pressure from density and temperature"
  external "C" p = TRANSFORM_Nitrogen_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end find_p_dT;

  redeclare pure function extends find_h_dT "Specific enthalpy from density and temperature"
  external "C" h = TRANSFORM_Nitrogen_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Nitrogen.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_dT;

  annotation (Documentation(info="<html>
<p>Nitrogen as gas, liquid, mixture of both and above the critical point (126.19 K, 33.96 bar). The properties come from tables that are part of this library: no other library or program is needed.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>0.2 to 400 bar.</td></tr>
<tr><td>Temperature</td><td>From the melting line (63.2 K, at 400 bar 71.6 K) to specific enthalpies of 2.3 MJ/kg, about 1980 K. The equations are made for up to 1000 K; above that they are extrapolated.</td></tr>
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
<p>Specific enthalpy is -122 kJ/kg for boiling liquid at 1 atm and 304 kJ/kg for gas at 20 &deg;C.</p>
<h4>References</h4>
<p>The tables are made with the script <code>Resources/python/make_fluid_tables.py</code> from CoolProp, which uses:</p>
<ul>
<li>Equation of state: R. Span, E. W. Lemmon, R. T. Jacobsen, W. Wagner, A. Yokozeki, J. Phys. Chem. Ref. Data 29 (2000) 1361-1433.</li>
<li>Viscosity: M. L. Huber, R. A. Perkins, E. W. Lemmon, Int. J. Thermophys. 45 (2024) 146.</li>
<li>Thermal conductivity: S. G. Sotiriadou, M. J. Assael, M. L. Huber, Int. J. Thermophys. 46 (2025) 42.</li>
<li>Surface tension: A. Mulero, I. Cachadi&ntilde;a, M. I. Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/Nitrogen/Nitrogen_ph.html\">Carbon dioxide, helium, nitrogen and hydrogen from tables</a> (web page).</p>
</html>"));
end Nitrogen_ph;
