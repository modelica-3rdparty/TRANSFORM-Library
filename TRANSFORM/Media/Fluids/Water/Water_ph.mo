within TRANSFORM.Media.Fluids.Water;
package Water_ph "Water and steam from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="Water_ph",
    substanceNames={"water"},
    SpecificEnthalpy(start=h_default, nominal=5.0e5),
    Density(start=150, nominal=500),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=500),
    fluidConstants=waterConstants,
    h_default=84007.3,
    p_critical=22064000,
    T_critical=647.096,
    p_min=1000,
    p_max=1000e5,
    h_max=7.4e6,
    sigma_a={0.2358,-0.147375},
    sigma_n={1.256,2.256});

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] waterConstants(
    each chemicalFormula="H2O",
    each structureFormula="H2O",
    each iupacName="oxidane",
    each casRegistryNumber="7732-18-5",
    each molarMass=0.018015268,
    each criticalMolarVolume=0.018015268/322,
    each triplePointTemperature=273.16,
    each triplePointPressure=611.657,
    each meltingPoint=273.15,
    each normalBoilingPoint=373.124,
    each acentricFactor=0.344,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=1.8,
    each hasCriticalData=true) "Constants of the fluid";

  redeclare pure function extends props_ph "All properties from pressure and specific enthalpy"
  external "C" TRANSFORM_Water_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  redeclare pure function extends sat_p "Properties of boiling liquid and saturated vapor from pressure"
  external "C" TRANSFORM_Water_sat(p, y)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  redeclare pure function extends find_h_pT "Specific enthalpy from pressure and temperature"
  external "C" h = TRANSFORM_Water_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_pT;

  redeclare pure function extends find_h_ps "Specific enthalpy from pressure and specific entropy"
  external "C" h = TRANSFORM_Water_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_ps;

  redeclare pure function extends find_p_T "Boiling pressure from temperature"
  external "C" p = TRANSFORM_Water_psat(T)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end find_p_T;

  redeclare pure function extends find_p_dT "Pressure from density and temperature"
  external "C" p = TRANSFORM_Water_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end find_p_dT;

  redeclare pure function extends find_h_dT "Specific enthalpy from density and temperature"
  external "C" h = TRANSFORM_Water_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_Water.h\"", IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end find_h_dT;

  annotation (Documentation(info="<html>
<p>Water as liquid, steam, mixture of both and above the critical point (373.95 &deg;C, 220.64 bar). It covers heating, boiling, condensing and cooling like <code>Modelica.Media.Water.StandardWater</code>. The properties come from tables that are part of this library: no other library or program is needed.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>0.01 to 1000 bar</td></tr>
<tr><td>Temperature</td><td>From -1 &deg;C to a specific enthalpy of 7.4 MJ/kg, about 2008 &deg;C. The equations are made for up to 1000 &deg;C; above that they are extrapolated.</td></tr>
</table>
<p>A volume outside this range stops the run with a message. The medium knows no ice: liquid that is colder than its freezing point stays liquid.</p>
<ul>
<li>The variable phase of a state is 0, not known, so that boiling starts no event. With <code>smoothModel = false</code> it is 1 or 2.</li>
<li>Within 0.005&nbsp;% of the critical pressure, density and temperature at a given specific enthalpy change in a straight line with the pressure. At the critical point itself heat capacity, conductivity and velocity of sound are not exact; the conductivity ends at 1 W/(m.K) there.</li>
<li>Next to the line where boiling starts and to that where it ends, over 10 J/kg or less, the kinks of temperature and density are rounded, so that a solver can pass them without an event. The density changes by 0.05 % at most and the temperature by 0.003 K.</li>
<li>In OpenModelica a <code>constant</code>, a parameter that fixes the structure of a model, or a state from fixed numbers, as in <code>setState_pT(5e5, 300)</code>, cannot be calculated with this medium: it cannot call C code while it translates. A state from parameters, as in <code>setState_pT(p, T)</code>, can.</li>
<li>In a mixture of liquid and vapor the heat capacity at constant pressure is the mean of both, weighted by mass. The heat capacity at constant volume, the expansion coefficient and the isothermal compressibility return 0 there.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The equations are the formulation for general and scientific use (IAPWS-95). <code>StandardWater</code> has the industrial formulation (IF97), which was fitted to it. Both have the same zero of enthalpy and entropy.</li>
<li>Above 100 bar <code>StandardWater</code> ends at 800 &deg;C.</li>
<li>Use this medium for boiling, condensation or steam above 165 bar. <code>StandardWater</code> can stop a run there in models with boiling, condensation or a wall near the boiling temperature, and at 350 &deg;C. The message is &quot;iteration failed&quot;; OpenModelica may only say &quot;Integrator failed&quot;.</li>
<li><code>StandardWater</code> begins at 0.0061 bar, this medium at 0.01 bar.</li>
<li>A model needs a change if it uses names that only <code>StandardWater</code> has, such as the variable <code>phase</code> of a volume or the input <code>region</code> of its functions.</li>
<li>States and saturation properties of one medium are not used with the other: near the boiling point the smallest difference turns liquid into steam.</li>
</ul>
<p>All components of one circuit need the same medium.</p>
<h4>Implementation</h4>
<p>The tables are part of the C code of the medium, so that a compiled model needs no file. They hold cubic splines for temperature, density, entropy, viscosity and thermal conductivity as functions of pressure and specific enthalpy. The lines of the grid follow the boiling line and meet at the critical point, so that no spline crosses the boiling line. All derivatives come from the same splines, so that the mass and energy of a volume fit to its density.</p>
<h4>References</h4>
<p>The tables are made with the script <code>Resources/python/make_fluid_tables.py</code> from CoolProp, which uses:</p>
<ul>
<li>Equation of state: W. Wagner, A. Pru&szlig;, J. Phys. Chem. Ref. Data 31 (2002) 387-535.</li>
<li>Viscosity: M. L. Huber et al., J. Phys. Chem. Ref. Data 38 (2009) 101-125.</li>
<li>Thermal conductivity: M. L. Huber et al., J. Phys. Chem. Ref. Data 41 (2012) 033102.</li>
<li>Surface tension: IAPWS R1-76, revised release of 2014.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/Water/Water_ph.html\">Water and steam from tables</a> (web page).</p>
</html>"));
end Water_ph;
