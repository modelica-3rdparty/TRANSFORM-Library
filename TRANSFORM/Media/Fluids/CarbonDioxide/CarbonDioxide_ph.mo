within TRANSFORM.Media.Fluids.CarbonDioxide;
package CarbonDioxide_ph "Carbon dioxide from property tables, with pressure and specific enthalpy as states"
  extends Modelica.Media.Interfaces.PartialTwoPhaseMedium(
    ThermoStates=Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    mediumName="CarbonDioxide_ph",
    substanceNames={"carbon dioxide"},
    singleState=false,
    SpecificEnthalpy(start=h_default, nominal=5.0e5),
    Density(start=10, nominal=500),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=350),
    smoothModel=true,
    onePhase=false,
    fluidConstants=carbonDioxideConstants,
    h_default=501599.2);

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] carbonDioxideConstants(
    each chemicalFormula="CO2",
    each structureFormula="O=C=O",
    each iupacName="carbon dioxide",
    each casRegistryNumber="124-38-9",
    each molarMass=0.0440098,
    each criticalMolarVolume=0.0440098/467.6,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each triplePointTemperature=216.592,
    each triplePointPressure=517964.34344772575,
    each meltingPoint=216.592,
    each normalBoilingPoint=194.686,
    each acentricFactor=0.22394,
    each dipoleMoment=0,
    each hasCriticalData=true) "Constants of the fluid";

  constant AbsolutePressure p_critical=7377298.373446752 "Critical pressure";
  constant Temperature T_critical=304.1282 "Critical temperature";
  constant AbsolutePressure p_min=0.5e5 "Lowest pressure of the tables";
  constant AbsolutePressure p_liquid=5.3e5 "Lowest pressure with liquid: a little below it solid carbon dioxide forms";
  constant AbsolutePressure p_max=400e5 "Highest pressure of the tables";
  constant SpecificEnthalpy h_max=1500e3 "Highest specific enthalpy of the tables";

  redeclare record extends SaturationProperties
  end SaturationProperties;

  redeclare record extends ThermodynamicState "Thermodynamic state"
    // types without a start value: equal to a state of a volume, a start value here could replace the one set in the volume
    SI.AbsolutePressure p "Pressure";
    SI.SpecificEnthalpy h "Specific enthalpy";
    SI.Density d "Density";
    SI.Temperature T "Temperature";
  end ThermodynamicState;

  redeclare replaceable model extends BaseProperties(
    h(stateSelect=if preferredMediumStates then StateSelect.prefer else StateSelect.default),
    p(stateSelect=if preferredMediumStates then StateSelect.prefer else StateSelect.default)) "Base properties of carbon dioxide"
  equation
    assert(p >= p_min and p <= p_max, "The pressure of carbon dioxide, " + String(p) + " Pa, is outside the tables: 0.5 to 400 bar.");
    assert(p >= p_liquid or h >= dewEnthalpy(sat),
      "Carbon dioxide of " + String(p) + " Pa and " + String(h) + " J/kg is outside the tables: below 5.3 bar they hold gas only, down to the temperature at which solid forms.");
    assert(h >= 80e3 + 8e-4*p and h <= h_max, "The specific enthalpy of carbon dioxide, " + String(h) + " J/kg, is outside the tables: from the melting line to 1500 kJ/kg.");
    MM = fluidConstants[1].molarMass;
    R_s = Modelica.Constants.R/MM;
    T = temperature_ph(p, h);
    d = density_ph(p, h);
    u = h - p/d;
    sat.psat = p;
    sat.Tsat = saturationTemperature(p);
    state = setState_ph(p, h);
  end BaseProperties;

  redeclare function extends setState_phX "State from pressure and specific enthalpy"
  algorithm
    state := ThermodynamicState(
      // 0 (not known) with smoothModel: a change of phase starts no event
      phase=if smoothModel then 0 else (if h < bubbleEnthalpy(SaturationProperties(psat=p, Tsat=0)) or h > dewEnthalpy(SaturationProperties(psat=p, Tsat=0)) or p > p_critical then 1 else 2),
      p=p,
      h=h,
      d=density_ph(p, h),
      T=temperature_ph(p, h));
    annotation (GenerateEvents=true, Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record from pressure and specific enthalpy.</p>
</html>"));
  end setState_phX;

  redeclare function extends setState_pTX "State from pressure and temperature: liquid up to the boiling temperature, vapor above it"
  algorithm
    state := setState_phX(p, h_pT(p, T), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record from pressure and temperature. A state from pressure and temperature is never a mixture.</p>
</html>"));
  end setState_pTX;

  redeclare function extends setState_psX "State from pressure and specific entropy"
  algorithm
    state := setState_phX(p, h_ps(p, s), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record from pressure and specific entropy.</p>
</html>"));
  end setState_psX;

  redeclare function extends setState_dTX "State from density and temperature"
  algorithm
    state := setState_phX(p_dT(d, T), h_dT(d, T), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record from density and temperature.</p>
</html>"));
  end setState_dTX;

  redeclare function setState_ph "State from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output ThermodynamicState state "State";
  algorithm
    state := setState_phX(p, h, fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the state from pressure and specific enthalpy.</p>
</html>"));
  end setState_ph;

  redeclare function setState_pT "State from pressure and temperature"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output ThermodynamicState state "State";
  algorithm
    state := setState_phX(p, h_pT(p, T), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the state from pressure and temperature.</p>
</html>"));
  end setState_pT;

  redeclare function setState_ps "State from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output ThermodynamicState state "State";
  algorithm
    state := setState_phX(p, h_ps(p, s), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the state from pressure and specific entropy.</p>
</html>"));
  end setState_ps;

  redeclare function setState_dT "State from density and temperature"
    extends Modelica.Icons.Function;
    input Density d "Density";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output ThermodynamicState state "State";
  algorithm
    state := setState_phX(p_dT(d, T), h_dT(d, T), fill(0.0, 0));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the state from density and temperature.</p>
</html>"));
  end setState_dT;

  redeclare function specificEnthalpy_pT "Specific enthalpy from pressure and temperature"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := h_pT(p, T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy from pressure and temperature.</p>
</html>"));
  end specificEnthalpy_pT;

  redeclare function specificEnthalpy_ps "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := h_ps(p, s);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy from pressure and specific entropy.</p>
</html>"));
  end specificEnthalpy_ps;

  redeclare function temperature_ps "Temperature from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Temperature T "Temperature";
  algorithm
    T := temperature_ph(p, h_ps(p, s));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the temperature from pressure and specific entropy.</p>
</html>"));
  end temperature_ps;

  redeclare function density_ps "Density from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Density d "Density";
  algorithm
    d := density_ph(p, h_ps(p, s));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density from pressure and specific entropy.</p>
</html>"));
  end density_ps;

  redeclare function specificEnthalpy_pTX "Specific enthalpy from pressure and temperature"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input Temperature T "Temperature";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := h_pT(p, T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy from pressure and temperature.</p>
</html>"));
  end specificEnthalpy_pTX;

  redeclare function specificEnthalpy_psX "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := h_ps(p, s);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy from pressure and specific entropy.</p>
</html>"));
  end specificEnthalpy_psX;

  redeclare function temperature_psX "Temperature from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Temperature T "Temperature";
  algorithm
    T := temperature_ph(p, h_ps(p, s));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the temperature from pressure and specific entropy.</p>
</html>"));
  end temperature_psX;

  redeclare function density_psX "Density from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Density d "Density";
  algorithm
    d := density_ph(p, h_ps(p, s));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density from pressure and specific entropy.</p>
</html>"));
  end density_psX;

  redeclare function density_phX "Density from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Density d "Density";
  algorithm
    d := density_ph(p, h);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density from pressure and specific enthalpy.</p>
</html>"));
  end density_phX;

  redeclare function temperature_phX "Temperature from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input MassFraction X[:]=reference_X "Not used: one substance";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Temperature T "Temperature";
  algorithm
    T := temperature_ph(p, h);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the temperature from pressure and specific enthalpy.</p>
</html>"));
  end temperature_phX;

  redeclare function density_pT "Density from pressure and temperature"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output Density d "Density";
  algorithm
    d := density_ph(p, h_pT(p, T));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density from pressure and temperature.</p>
</html>"));
  end density_pT;

  redeclare function specificEnthalpy_dT "Specific enthalpy from density and temperature"
    extends Modelica.Icons.Function;
    input Density d "Density";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := h_dT(d, T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy from density and temperature.</p>
</html>"));
  end specificEnthalpy_dT;

  redeclare function pressure_dT "Pressure from density and temperature"
    extends Modelica.Icons.Function;
    input Density d "Density";
    input Temperature T "Temperature";
    input FixedPhase phase=0 "Not used: the phase follows from the state";
    output AbsolutePressure p "Pressure";
  algorithm
    p := p_dT(d, T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the pressure from density and temperature.</p>
</html>"));
  end pressure_dT;

  redeclare function setSat_p "Saturation from pressure"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    output SaturationProperties sat "Saturation";
  algorithm
    sat := SaturationProperties(psat=p, Tsat=saturationTemperature(p));
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the boiling temperature and pressure for a pressure.</p>
</html>"));
  end setSat_p;

  redeclare function setSat_T "Saturation from temperature"
    extends Modelica.Icons.Function;
    input Temperature T "Temperature";
    output SaturationProperties sat "Saturation";
  algorithm
    sat := SaturationProperties(psat=saturationPressure(T), Tsat=T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the boiling temperature and pressure for a temperature.</p>
</html>"));
  end setSat_T;

  redeclare function extends setBubbleState "State of boiling liquid"
  algorithm
    state := ThermodynamicState(
      phase=phase,
      p=sat.psat,
      h=bubbleEnthalpy(sat),
      d=bubbleDensity(sat),
      T=saturationTemperature(sat.psat));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record of boiling liquid. Above the critical pressure it gives the state at the critical pressure.</p>
</html>"));
  end setBubbleState;

  redeclare function extends setDewState "State of saturated vapor"
  algorithm
    state := ThermodynamicState(
      phase=phase,
      p=sat.psat,
      h=dewEnthalpy(sat),
      d=dewDensity(sat),
      T=saturationTemperature(sat.psat));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the thermodynamic state record of saturated vapor. Above the critical pressure it gives the state at the critical pressure.</p>
</html>"));
  end setDewState;

  redeclare function extends setSmoothState "Smooth transition between state_a and state_b"
    import Modelica.Media.Common.smoothStep;
  algorithm
    state := setState_ph(smoothStep(x, state_a.p, state_b.p, x_small), smoothStep(x, state_a.h, state_b.h, x_small));
    annotation (Inline=true, Documentation(info="<html>
<p>This function changes smoothly from state_a to state_b while x goes from x_small to -x_small.</p>
</html>"));
  end setSmoothState;

  redeclare function density_ph "Density from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input FixedPhase phase=0 "Not used: the phase follows from p and h";
    output Density d "Density";
  algorithm
    d := value_ph(p, h, props_ph(p, h), 2, 7, 6);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density from pressure and specific enthalpy.</p>
</html>"));
  end density_ph;

  redeclare function temperature_ph "Temperature from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input FixedPhase phase=0 "Not used: the phase follows from p and h";
    output Temperature T "Temperature";
  algorithm
    T := value_ph(p, h, props_ph(p, h), 1, 10, 9);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the temperature from pressure and specific enthalpy.</p>
</html>"));
  end temperature_ph;

  redeclare function extends density "Density"
  algorithm
    d := state.d;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the density of a state.</p>
</html>"));
  end density;

  redeclare function extends temperature "Temperature"
  algorithm
    T := state.T;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the temperature of a state.</p>
</html>"));
  end temperature;

  redeclare function extends pressure "Pressure"
  algorithm
    p := state.p;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the pressure of a state.</p>
</html>"));
  end pressure;

  redeclare function extends specificEnthalpy "Specific enthalpy"
  algorithm
    h := state.h;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific enthalpy of a state.</p>
</html>"));
  end specificEnthalpy;

  redeclare function extends specificInternalEnergy "Specific internal energy"
  algorithm
    u := state.h - state.p/state.d;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific internal energy of a state.</p>
</html>"));
  end specificInternalEnergy;

  redeclare function extends specificEntropy "Specific entropy"
  algorithm
    s := s_ph(state.p, state.h, props_ph(state.p, state.h));
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific entropy of a state.</p>
</html>"));
  end specificEntropy;

  redeclare function extends specificGibbsEnergy "Specific Gibbs energy"
  algorithm
    g := state.h - state.T*specificEntropy(state);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific Gibbs energy of a state.</p>
</html>"));
  end specificGibbsEnergy;

  redeclare function extends specificHelmholtzEnergy "Specific Helmholtz energy"
  algorithm
    f := state.h - state.p/state.d - state.T*specificEntropy(state);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific Helmholtz energy of a state.</p>
</html>"));
  end specificHelmholtzEnergy;

  redeclare function extends dynamicViscosity "Dynamic viscosity"
  algorithm
    eta := item_ph(state.p, state.h, props_ph(state.p, state.h), 4);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the dynamic viscosity of a state. In a mixture of liquid and vapor it is the value of the homogeneous model, 1/((1 - x)/eta_liquid + x/eta_vapor).</p>
</html>"));
  end dynamicViscosity;

  redeclare function extends thermalConductivity "Thermal conductivity"
  algorithm
    lambda := item_ph(state.p, state.h, props_ph(state.p, state.h), 5);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the thermal conductivity of a state. In a mixture of liquid and vapor it is the mean of both, weighted by mass. It is limited to 1 W/(m.K) next to the critical point, where it has no upper bound.</p>
</html>"));
  end thermalConductivity;

  redeclare function extends specificHeatCapacityCp "Specific heat capacity at constant pressure"
  algorithm
    cp := item_ph(state.p, state.h, props_ph(state.p, state.h), 8);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific heat capacity at constant pressure. It is infinite in a mixture of liquid and vapor; 0 is returned there.</p>
</html>"));
  end specificHeatCapacityCp;

  redeclare function extends density_derp_h "Derivative of density by pressure at constant specific enthalpy"
  algorithm
    ddph := item_ph(state.p, state.h, props_ph(state.p, state.h), 7);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the derivative of density by pressure at constant specific enthalpy of a state.</p>
</html>"));
  end density_derp_h;

  redeclare function extends density_derh_p "Derivative of density by specific enthalpy at constant pressure"
  algorithm
    ddhp := item_ph(state.p, state.h, props_ph(state.p, state.h), 6);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the derivative of density by specific enthalpy at constant pressure of a state.</p>
</html>"));
  end density_derh_p;

  redeclare function extends isobaricExpansionCoefficient "Isobaric expansion coefficient"
  algorithm
    beta := -density_derh_p(state)*specificHeatCapacityCp(state)/state.d;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the isobaric expansion coefficient. It is infinite in a mixture of liquid and vapor; 0 is returned there.</p>
</html>"));
  end isobaricExpansionCoefficient;

  redeclare function extends isothermalCompressibility "Isothermal compressibility"
  algorithm
    kappa := if item_ph(state.p, state.h, props_ph(state.p, state.h), 12) > 1.5 then 0 else (density_derp_h(state) + density_derh_p(state)*(1 - state.T*isobaricExpansionCoefficient(state))/state.d)/state.d;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the isothermal compressibility. It is infinite in a mixture of liquid and vapor; 0 is returned there.</p>
</html>"));
  end isothermalCompressibility;

  redeclare function extends specificHeatCapacityCv "Specific heat capacity at constant volume"
  algorithm
    cv := if item_ph(state.p, state.h, props_ph(state.p, state.h), 12) > 1.5 then 0 else specificHeatCapacityCp(state) - state.T*isobaricExpansionCoefficient(state)^2/(state.d*isothermalCompressibility(state));
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the specific heat capacity at constant volume. In a mixture of liquid and vapor it is not calculated; 0 is returned there.</p>
</html>"));
  end specificHeatCapacityCv;

  redeclare function extends velocityOfSound "Velocity of sound"
  algorithm
    a := 1/sqrt(max(density_derp_h(state) + density_derh_p(state)/state.d, 1e-8));
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the velocity of sound. In a mixture of liquid and vapor it is the value for a mixture that stays at equilibrium.</p>
</html>"));
  end velocityOfSound;

  redeclare function extends isentropicExponent "Ratio of the specific heat capacities"
  algorithm
    gamma := if item_ph(state.p, state.h, props_ph(state.p, state.h), 12) > 1.5 then 0 else specificHeatCapacityCp(state)/specificHeatCapacityCv(state);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the ratio of the specific heat capacities at constant pressure and at constant volume. In a mixture of liquid and vapor 0 is returned.</p>
</html>"));
  end isentropicExponent;

  redeclare function extends isentropicEnthalpy "Specific enthalpy after a change of pressure at constant entropy"
  algorithm
    h_is := h_ps(p_downstream, specificEntropy(refState));
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy at the pressure p_downstream and the entropy of refState, for example behind an ideal compressor or turbine.</p>
</html>"));
  end isentropicEnthalpy;

  redeclare function extends saturationTemperature "Boiling temperature"
  algorithm
    T := value_sat(p, sat_p(p), 1);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the boiling temperature. Above the critical pressure it is the critical temperature, below 5.3 bar the lowest temperature of the gas, at which solid forms.</p>
</html>"));
  end saturationTemperature;

  redeclare function extends saturationPressure "Boiling pressure"
  algorithm
    p := p_T(T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the boiling pressure. Above the critical temperature it is the critical pressure, below 217 K the pressure at which solid forms from gas.</p>
</html>"));
  end saturationPressure;

  redeclare function extends saturationTemperature_derp "Derivative of the boiling temperature by pressure"
  algorithm
    dTp := item_sat(p, sat_p(p), 2);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the derivative of the boiling temperature by pressure.</p>
</html>"));
  end saturationTemperature_derp;

  redeclare function extends bubbleEnthalpy "Specific enthalpy of boiling liquid"
  algorithm
    hl := value_sat(sat.psat, sat_p(sat.psat), 2);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy of boiling liquid.</p>
</html>"));
  end bubbleEnthalpy;

  redeclare function extends dBubbleEnthalpy_dPressure "Derivative of the specific enthalpy of boiling liquid by pressure"
  algorithm
    dhldp := item_sat(sat.psat, sat_p(sat.psat), 4);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the derivative of the specific enthalpy of boiling liquid by pressure.</p>
</html>"));
  end dBubbleEnthalpy_dPressure;

  redeclare function extends bubbleDensity "Density of boiling liquid"
  algorithm
    dl := value_sat(sat.psat, sat_p(sat.psat), 3);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density of boiling liquid.</p>
</html>"));
  end bubbleDensity;

  redeclare function extends dBubbleDensity_dPressure "Derivative of the density of boiling liquid by pressure"
  algorithm
    ddldp := item_sat(sat.psat, sat_p(sat.psat), 6);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the derivative of the density of boiling liquid by pressure.</p>
</html>"));
  end dBubbleDensity_dPressure;

  redeclare function extends bubbleEntropy "Specific entropy of boiling liquid"
  algorithm
    sl := value_sat(sat.psat, sat_p(sat.psat), 4);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific entropy of boiling liquid.</p>
</html>"));
  end bubbleEntropy;

  redeclare function extends dewEnthalpy "Specific enthalpy of saturated vapor"
  algorithm
    hv := value_sat(sat.psat, sat_p(sat.psat), 5);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific enthalpy of saturated vapor.</p>
</html>"));
  end dewEnthalpy;

  redeclare function extends dDewEnthalpy_dPressure "Derivative of the specific enthalpy of saturated vapor by pressure"
  algorithm
    dhvdp := item_sat(sat.psat, sat_p(sat.psat), 10);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the derivative of the specific enthalpy of saturated vapor by pressure.</p>
</html>"));
  end dDewEnthalpy_dPressure;

  redeclare function extends dewDensity "Density of saturated vapor"
  algorithm
    dv := value_sat(sat.psat, sat_p(sat.psat), 6);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density of saturated vapor.</p>
</html>"));
  end dewDensity;

  redeclare function extends dDewDensity_dPressure "Derivative of the density of saturated vapor by pressure"
  algorithm
    ddvdp := item_sat(sat.psat, sat_p(sat.psat), 12);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the derivative of the density of saturated vapor by pressure.</p>
</html>"));
  end dDewDensity_dPressure;

  redeclare function extends dewEntropy "Specific entropy of saturated vapor"
  algorithm
    sv := value_sat(sat.psat, sat_p(sat.psat), 7);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific entropy of saturated vapor.</p>
</html>"));
  end dewEntropy;

  redeclare function extends surfaceTension "Surface tension between boiling liquid and saturated vapor"
  algorithm
    sigma := 0.07863*max(1 - sat.Tsat/T_critical, 0)^1.254;
    annotation (Documentation(info="<html>
<p>This function calculates the surface tension with the correlation of Mulero, Cachadi&ntilde;a and Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.</p>
</html>"));
  end surfaceTension;

  pure function props_ph "All properties from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    output Real y[12] "Temperature, density, entropy, viscosity, conductivity, derivatives of density by h and by p, cp, 1/cp, derivative of T by p, quality, phase";
  external "C" TRANSFORM_CarbonDioxide_ph(p, h, y)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  pure function sat_p "Properties of boiling liquid and saturated vapor from pressure"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    output Real y[14] "Temperature; enthalpy, density, entropy of the liquid; the same of the vapor; each followed by its derivative by pressure";
  external "C" TRANSFORM_CarbonDioxide_sat(p, y)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      Documentation(info="<html>
<p>This function reads the saturation line from the tables in one call.</p>
</html>"));
  end sat_p;

  function item_ph "One value of props_ph with its time derivative"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    input Integer i "Number of the value";
    output Real v "Value";
  algorithm
    v := y[i];
    annotation (
      Inline=false,
      LateInline=true,
      derivative(noDerivative=y) = item_ph_der,
      Documentation(info="<html>
<p>This function gives a value whose derivatives are not in the tables.</p>
</html>"));
  end item_ph;

  function item_ph_der "Time derivative of item_ph"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    input Integer i "Number of the value";
    input Real p_der "Time derivative of the pressure";
    input Real h_der "Time derivative of the specific enthalpy";
    output Real v_der "Time derivative of the value";
  protected
    constant Real eps=1e-4 "Step in pressure, relative";
    constant SI.SpecificEnthalpy dh=20 "Step in specific enthalpy";
    Real a[12] "Properties at a higher pressure";
    Real b[12] "Properties at a lower pressure";
    Real c[12] "Properties at a higher specific enthalpy";
    Real d[12] "Properties at a lower specific enthalpy";
  algorithm
    a := props_ph(p*(1 + eps), h);
    b := props_ph(p*(1 - eps), h);
    c := props_ph(p, h + dh);
    d := props_ph(p, h - dh);
    v_der := (a[i] - b[i])/(2*eps*p)*p_der + (c[i] - d[i])/(2*dh)*h_der;
    annotation (Inline=false, Documentation(info="<html>
<p>The derivatives by pressure and by specific enthalpy are differences over a small step.</p>
</html>"));
  end item_ph_der;

  function item_sat "One value of sat_p with its time derivative"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input Real y[:] "Properties at p from sat_p";
    input Integer i "Number of the value";
    output Real v "Value";
  algorithm
    v := y[i];
    annotation (
      Inline=false,
      LateInline=true,
      derivative(noDerivative=y) = item_sat_der,
      Documentation(info="<html>
<p>This function gives a value whose derivatives are not in the tables.</p>
</html>"));
  end item_sat;

  function item_sat_der "Time derivative of item_sat"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input Real y[:] "Properties at p from sat_p";
    input Integer i "Number of the value";
    input Real p_der "Time derivative of the pressure";
    output Real v_der "Time derivative of the value";
  protected
    constant Real eps=1e-4 "Step in pressure, relative";
    Real a[14] "Properties at a higher pressure";
    Real b[14] "Properties at a lower pressure";
  algorithm
    a := sat_p(p*(1 + eps));
    b := sat_p(p*(1 - eps));
    v_der := (a[i] - b[i])/(2*eps*p)*p_der;
    annotation (Inline=false, Documentation(info="<html>
<p>The derivative by pressure is a difference over a small step.</p>
</html>"));
  end item_sat_der;

  function value_ph "One property with its time derivative"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    input Integer i "Number of the property in y";
    input Integer ip "Number of its derivative by pressure";
    input Integer ih "Number of its derivative by specific enthalpy";
    output Real v "Value";
  algorithm
    v := y[i];
    annotation (
      Inline=false,
      LateInline=true,
      derivative(noDerivative=y) = value_ph_der,
      Documentation(info="<html>
<p>This function gives one property. The properties are an input so that they are calculated once for all functions that need them.</p>
</html>"));
  end value_ph;

  function value_ph_der "Time derivative of value_ph"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    input Integer i "Number of the property in y";
    input Integer ip "Number of its derivative by pressure";
    input Integer ih "Number of its derivative by specific enthalpy";
    input Real p_der "Time derivative of the pressure";
    input Real h_der "Time derivative of the specific enthalpy";
    output Real v_der "Time derivative of the value";
  algorithm
    v_der := y[ip]*p_der + y[ih]*h_der;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the time derivative of a property.</p>
</html>"));
  end value_ph_der;

  function s_ph "Specific entropy with its time derivative"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    output SI.SpecificEntropy s "Specific entropy";
  algorithm
    s := y[3];
    annotation (
      Inline=false,
      LateInline=true,
      derivative(noDerivative=y) = s_ph_der,
      Documentation(info="<html>
<p>This function gives the specific entropy.</p>
</html>"));
  end s_ph;

  function s_ph_der "Time derivative of s_ph"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Real y[:] "Properties at p and h from props_ph";
    input Real p_der "Time derivative of the pressure";
    input Real h_der "Time derivative of the specific enthalpy";
    output Real s_der "Time derivative of the specific entropy";
  algorithm
    s_der := (h_der - p_der/y[2])/y[1];
    annotation (Inline=true, Documentation(info="<html>
<p>From T ds = dh - dp/d, which holds for liquid, vapor and their mixture.</p>
</html>"));
  end s_ph_der;

  function value_sat "One property of the saturation line with its time derivative"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input Real y[:] "Properties at p from sat_p";
    input Integer i "Number of the property";
    output Real v "Value";
  algorithm
    v := y[2*i - 1];
    annotation (
      Inline=false,
      LateInline=true,
      derivative(noDerivative=y) = value_sat_der,
      Documentation(info="<html>
<p>This function gives one property of the saturation line.</p>
</html>"));
  end value_sat;

  function value_sat_der "Time derivative of value_sat"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input Real y[:] "Properties at p from sat_p";
    input Integer i "Number of the property";
    input Real p_der "Time derivative of the pressure";
    output Real v_der "Time derivative of the value";
  algorithm
    v_der := y[2*i]*p_der;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the time derivative of a property of the saturation line.</p>
</html>"));
  end value_sat_der;

  pure function h_pT "Specific enthalpy from pressure and temperature"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  external "C" h = TRANSFORM_CarbonDioxide_h_pT(p, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      derivative = h_pT_der,
      Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end h_pT;

  function h_pT_der "Time derivative of h_pT"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.Temperature T "Temperature";
    input Real p_der "Time derivative of the pressure";
    input Real T_der "Time derivative of the temperature";
    output Real h_der "Time derivative of the specific enthalpy";
  protected
    Real y[12] "Properties";
  algorithm
    // colder than gas can be, h_pT goes on with the heat capacity at the cold end of the gas
    y := props_ph(p, if p < p_liquid then max(h_pT(p, T), value_sat(p, sat_p(p), 5)) else h_pT(p, T));
    h_der := y[8]*(T_der - y[10]*p_der);
    annotation (Inline=false, Documentation(info="<html>
<p>The jump at the boiling temperature has no derivative and is left out.</p>
</html>"));
  end h_pT_der;

  pure function h_ps "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEntropy s "Specific entropy";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  external "C" h = TRANSFORM_CarbonDioxide_h_ps(p, s)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      derivative = h_ps_der,
      Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end h_ps;

  function h_ps_der "Time derivative of h_ps"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEntropy s "Specific entropy";
    input Real p_der "Time derivative of the pressure";
    input Real s_der "Time derivative of the specific entropy";
    output Real h_der "Time derivative of the specific enthalpy";
  protected
    Real y[12] "Properties";
  algorithm
    y := props_ph(p, h_ps(p, s));
    h_der := y[1]*s_der + p_der/y[2];
    annotation (Inline=false, Documentation(info="<html>
<p>From dh = T ds + dp/d, which holds for liquid, vapor and their mixture.</p>
</html>"));
  end h_ps_der;

  pure function p_T "Boiling pressure from temperature"
    extends Modelica.Icons.Function;
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Boiling pressure";
  external "C" p = TRANSFORM_CarbonDioxide_psat(T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      derivative = p_T_der,
      Documentation(info="<html>
<p>This function searches the boiling pressure in the tables.</p>
</html>"));
  end p_T;

  function p_T_der "Time derivative of p_T"
    extends Modelica.Icons.Function;
    input SI.Temperature T "Temperature";
    input Real T_der "Time derivative of the temperature";
    output Real p_der "Time derivative of the boiling pressure";
  protected
    Real y[14] "Properties of the saturation line";
  algorithm
    y := sat_p(p_T(T));
    p_der := if y[2] > 0 then T_der/y[2] else 0;
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the boiling pressure.</p>
</html>"));
  end p_T_der;

  pure function p_dT "Pressure from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Pressure";
  external "C" p = TRANSFORM_CarbonDioxide_p_dT(d, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      derivative = p_dT_der,
      Documentation(info="<html>
<p>This function searches the pressure in the tables.</p>
</html>"));
  end p_dT;

  function p_dT_der "Time derivative of p_dT"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    input Real d_der "Time derivative of the density";
    input Real T_der "Time derivative of the temperature";
    output Real p_der "Time derivative of the pressure";
  protected
    Real y[12] "Properties";
  algorithm
    y := props_ph(p_dT(d, T), h_dT(d, T));
    // one phase: d(d) = y[7]*dp + y[6]*dh with dh = y[8]*(dT - y[10]*dp); mixture: the pressure follows the temperature
    p_der := if y[12] > 1.5 then T_der/y[10] else (d_der - y[6]*y[8]*T_der)/(y[7] - y[6]*y[8]*y[10]);
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the pressure.</p>
</html>"));
  end p_dT_der;

  pure function h_dT "Specific enthalpy from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  external "C" h = TRANSFORM_CarbonDioxide_h_dT(d, T)
    annotation (Include="#include \"TRANSFORM_CarbonDioxide.h\"",
      IncludeDirectory="modelica://TRANSFORM/Resources/Include");
    annotation (
      derivative = h_dT_der,
      Documentation(info="<html>
<p>This function searches the specific enthalpy in the tables.</p>
</html>"));
  end h_dT;

  function h_dT_der "Time derivative of h_dT"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    input Real d_der "Time derivative of the density";
    input Real T_der "Time derivative of the temperature";
    output Real h_der "Time derivative of the specific enthalpy";
  protected
    Real y[12] "Properties";
  algorithm
    y := props_ph(p_dT(d, T), h_dT(d, T));
    h_der := (d_der - y[7]*p_dT_der(d, T, d_der, T_der))/y[6];
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the specific enthalpy.</p>
</html>"));
  end h_dT_der;

  annotation (Documentation(info="<html>
<p>Carbon dioxide as gas, liquid, mixture of both and above the critical point. The properties come from tables in a file of this library: no other library or program is needed.</p>
<h4>Range</h4>
<ul>
<li>Pressure: 0.5 to 400 bar. Below 5.3 bar gas only, down to the temperature at which solid carbon dioxide forms (195 K at 1 bar).</li>
<li>Specific enthalpy: from the melting line, about 217 K, to 1500 kJ/kg, about 1187 K. The equation of state is made for temperatures up to 1100 K; above that it is extrapolated.</li>
</ul>
<p>The run stops with a message outside this range.</p>
<h4>Method</h4>
<p>The tables are part of the C code of the medium, so that a compiled model needs no file. They hold cubic splines for temperature, density, entropy, viscosity and thermal conductivity as functions of pressure and specific enthalpy. The lines of the grid follow the boiling line and meet at the critical point, so that no spline crosses the boiling line. All derivatives come from the same splines, so that the mass and energy of a volume fit to its density.</p>
<p>Specific enthalpy is 200 kJ/kg and specific entropy 1 kJ/(kg.K) for boiling liquid at 0 &deg;C.</p>
<h4>Limits</h4>
<ul>
<li>The variable phase of a state is 0, not known, so that boiling starts no event. With <code>smoothModel = false</code> it is 1 or 2.</li>
<li>Next to the critical point (within 0.03&nbsp;% of the critical pressure) the derivatives by pressure are mean values of a narrow band. At the point itself heat capacity, conductivity and velocity of sound are not exact.</li>
<li>In OpenModelica a <code>constant</code>, or a parameter that fixes the structure of a model, cannot be calculated with this medium: it cannot call C code while it translates. Other parameters and start values can.</li>
<li>In a mixture of liquid and vapor the heat capacities, the expansion coefficient and the isothermal compressibility return 0.</li>
</ul>
<h4>References</h4>
<p>The tables are made with the script <code>Resources/python/make_co2_tables.py</code> from CoolProp, which uses:</p>
<ul>
<li>Equation of state: R. Span, W. Wagner, J. Phys. Chem. Ref. Data 25 (1996) 1509-1596.</li>
<li>Viscosity: A. Laesecke, C. D. Muzny, J. Phys. Chem. Ref. Data 46 (2017) 013107.</li>
<li>Thermal conductivity: M. L. Huber et al., J. Phys. Chem. Ref. Data 45 (2016) 013102.</li>
<li>CoolProp: I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508.</li>
</ul>
</html>"));
end CarbonDioxide_ph;
