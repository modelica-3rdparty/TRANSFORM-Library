within TRANSFORM.Media.Interfaces.Fluids;
partial package PartialTabulatedTwoPhaseMedium "Fluid with liquid, vapor and supercritical states from property tables"
  extends Modelica.Media.Interfaces.PartialTwoPhaseMedium(
    ThermoStates=Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    singleState=false,
    smoothModel=true,
    onePhase=false);

  constant AbsolutePressure p_critical "Critical pressure";
  constant Temperature T_critical "Critical temperature";
  constant AbsolutePressure p_min "Lowest pressure of the tables";
  constant AbsolutePressure p_liquid=p_min "Lowest pressure with liquid; below it the tables hold gas only";
  constant AbsolutePressure p_max "Highest pressure of the tables";
  constant SpecificEnthalpy h_max "Highest specific enthalpy of the tables";
  constant SI.SurfaceTension sigma_a[:] "Factors of the surface tension";
  constant Real sigma_n[size(sigma_a, 1)] "Exponents of the surface tension";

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
    p(stateSelect=if preferredMediumStates then StateSelect.prefer else StateSelect.default)) "Base properties"
  equation
    // a pressure from density and temperature is a little too low next to the start of boiling
    assert(p >= p_min*(1 - 1e-5) and p <= p_max, "The pressure of " + mediumName + ", " + String(p) + " Pa, is outside the tables: " + String(p_min) + " to " + String(p_max) + " Pa.");
    assert(h >= item_ph(p, h, props_ph(p, h), 13) and h <= h_max, "The specific enthalpy of " + mediumName + ", " + String(h) + " J/kg at " + String(p)
       + " Pa, is outside the tables: they go from the temperature at which it freezes, or their lowest temperature, to " + String(h_max) + " J/kg.");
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
<p>This function gives the specific heat capacity at constant pressure. In a mixture of liquid and vapor it is the mean of both, weighted by mass: heat is taken up at constant temperature there, so that the value only serves for correlations.</p>
</html>"));
  end specificHeatCapacityCp;

  redeclare function extends density_derp_h "Derivative of density by pressure at constant specific enthalpy"
  algorithm
    ddph := item_ph(state.p, state.h, props_ph(state.p, state.h), 15);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the derivative of density by pressure at constant specific enthalpy of a state.</p>
</html>"));
  end density_derp_h;

  redeclare function extends density_derh_p "Derivative of density by specific enthalpy at constant pressure"
  algorithm
    ddhp := item_ph(state.p, state.h, props_ph(state.p, state.h), 14);
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the derivative of density by specific enthalpy at constant pressure of a state.</p>
</html>"));
  end density_derh_p;

  redeclare function extends isobaricExpansionCoefficient "Isobaric expansion coefficient"
  algorithm
    beta := if item_ph(state.p, state.h, props_ph(state.p, state.h), 12) > 1.5 then 0 else -density_derh_p(state)*specificHeatCapacityCp(state)/state.d;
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

  redeclare function extends isentropicExponent "Isentropic exponent"
  algorithm
    gamma := state.d*velocityOfSound(state)^2/state.p;
    annotation (Inline=true, Documentation(info="<html>
<p>This function gives the isentropic exponent d*a^2/p with the velocity of sound a: along a line of constant entropy p/d^gamma is constant. For an ideal gas it is the ratio of the specific heat capacities.</p>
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
<p>This function calculates the boiling temperature. Above the critical pressure it is the critical temperature, below p_liquid the lowest temperature of the gas, at which solid forms.</p>
</html>"));
  end saturationTemperature;

  redeclare function extends saturationPressure "Boiling pressure"
  algorithm
    p := p_T(T);
    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the boiling pressure. Above the critical temperature it is the critical pressure, below the temperature at p_liquid the pressure at which solid forms from gas; it is not lower than p_min.</p>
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
    sigma := max(sum(sigma_a[i]*max(1 - sat.Tsat/T_critical, 0)^sigma_n[i] for i in 1:size(sigma_a, 1)), 0);
    annotation (Documentation(info="<html>
<p>This function calculates the surface tension with the correlation of Mulero, Cachadi&ntilde;a and Parra, J. Phys. Chem. Ref. Data 41 (2012) 043105.
Just below the critical temperature the sum of its terms is negative for some fluids; the function gives 0 there.</p>
</html>"));
  end surfaceTension;

  replaceable partial pure function props_ph "All properties from pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    output Real y[15] "Temperature, density, entropy, viscosity, conductivity, derivatives of density by h and by p, cp, 1/cp, derivative of T by p, quality, phase, lowest specific enthalpy at p, the two derivatives of density without the rounding at the ends of the mixture";
    annotation (
      Documentation(info="<html>
<p>This function reads all properties from the tables in one call.</p>
</html>"));
  end props_ph;

  replaceable partial pure function sat_p "Properties of boiling liquid and saturated vapor from pressure"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    output Real y[14] "Temperature; enthalpy, density, entropy of the liquid; the same of the vapor; each followed by its derivative by pressure";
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
    constant SI.SpecificEnthalpy dh=3.5e-4*Modelica.Constants.R/fluidConstants[1].molarMass*T_critical "Step in specific enthalpy";
    Real a[15] "Properties at a higher pressure";
    Real b[15] "Properties at a lower pressure";
    Real c[15] "Properties at a higher specific enthalpy";
    Real d[15] "Properties at a lower specific enthalpy";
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

  replaceable partial pure function find_h_pT "Specific enthalpy from pressure and temperature"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
    annotation (Documentation(info="<html>
<p>This function reads the tables; the package of the fluid gives the call.</p>
</html>"));
  end find_h_pT;

  function h_pT "Specific enthalpy from pressure and temperature"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := find_h_pT(p, T);
    annotation (
      Inline=false,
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
    Real y[15] "Properties";
  algorithm
    // colder than gas can be, h_pT goes on with the heat capacity at the cold end of the gas
    y := props_ph(p, if p < p_liquid then max(h_pT(p, T), value_sat(p, sat_p(p), 5)) else h_pT(p, T));
    // slope of the temperature: next to the boiling line it is not 1/cp
    h_der := (T_der - y[10]*p_der)*(if y[9] > 0 then 1/y[9] else y[8]);
    annotation (Inline=false, Documentation(info="<html>
<p>The jump at the boiling temperature has no derivative and is left out.</p>
</html>"));
  end h_pT_der;

  replaceable partial pure function find_h_ps "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEntropy s "Specific entropy";
    output SI.SpecificEnthalpy h "Specific enthalpy";
    annotation (Documentation(info="<html>
<p>This function reads the tables; the package of the fluid gives the call.</p>
</html>"));
  end find_h_ps;

  function h_ps "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEntropy s "Specific entropy";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := find_h_ps(p, s);
    annotation (
      Inline=false,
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
    Real y[15] "Properties";
  algorithm
    y := props_ph(p, h_ps(p, s));
    h_der := y[1]*s_der + p_der/y[2];
    annotation (Inline=false, Documentation(info="<html>
<p>From dh = T ds + dp/d, which holds for liquid, vapor and their mixture.</p>
</html>"));
  end h_ps_der;

  replaceable partial pure function find_p_T "Boiling pressure from temperature"
    extends Modelica.Icons.Function;
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Boiling pressure";
    annotation (Documentation(info="<html>
<p>This function reads the tables; the package of the fluid gives the call.</p>
</html>"));
  end find_p_T;

  function p_T "Boiling pressure from temperature"
    extends Modelica.Icons.Function;
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Boiling pressure";
  algorithm
    p := find_p_T(T);
    annotation (
      Inline=false,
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
    // outside the tables p_T is constant
    p_der := if y[2] > 0 and T > y[1]*(1 - 1e-9) then T_der/y[2] else 0;
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the boiling pressure.</p>
</html>"));
  end p_T_der;

  replaceable partial pure function find_p_dT "Pressure from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Pressure";
    annotation (Documentation(info="<html>
<p>This function reads the tables; the package of the fluid gives the call.</p>
</html>"));
  end find_p_dT;

  function p_dT "Pressure from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.AbsolutePressure p "Pressure";
  algorithm
    p := find_p_dT(d, T);
    annotation (
      Inline=false,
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
    Real y[15] "Properties";
    Real z[14] "Properties of the saturation line";
    Real c "Slope of the specific enthalpy over the temperature";
  algorithm
    y := props_ph(p_dT(d, T), h_dT(d, T));
    z := sat_p(p_dT(d, T));
    c := if y[9] > 0 then 1/y[9] else y[8];
    // one phase: d(d) = y[7]*dp + y[6]*dh with dh = c*(dT - y[10]*dp); mixture: the pressure follows the boiling temperature
    // at the critical point the boiling line ends, and its slope is 0 there
    p_der := if y[12] > 1.5 then (if z[2] > 0 then T_der/z[2] else 0) else (d_der - y[6]*c*T_der)/(y[7] - y[6]*c*y[10]);
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the pressure.</p>
</html>"));
  end p_dT_der;

  replaceable partial pure function find_h_dT "Specific enthalpy from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
    annotation (Documentation(info="<html>
<p>This function reads the tables; the package of the fluid gives the call.</p>
</html>"));
  end find_h_dT;

  function h_dT "Specific enthalpy from density and temperature"
    extends Modelica.Icons.Function;
    input SI.Density d "Density";
    input SI.Temperature T "Temperature";
    output SI.SpecificEnthalpy h "Specific enthalpy";
  algorithm
    h := find_h_dT(d, T);
    annotation (
      Inline=false,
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
    Real y[15] "Properties";
    Real c "Slope of the specific enthalpy over the temperature";
  algorithm
    y := props_ph(p_dT(d, T), h_dT(d, T));
    c := if y[9] > 0 then 1/y[9] else y[8];
    // one phase: by the temperature, because the density of water has a maximum; mixture: by the density
    h_der := if y[12] > 1.5 then (d_der - y[15]*p_dT_der(d, T, d_der, T_der))/y[14] else c*(T_der - y[10]*p_dT_der(d, T, d_der, T_der));
    annotation (Inline=false, Documentation(info="<html>
<p>This function gives the time derivative of the specific enthalpy.</p>
</html>"));
  end h_dT_der;

  annotation (Documentation(info="<html>
<p>This package is the base of pure fluids whose properties are read from tables, such as <a href=\"modelica://TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph\">CarbonDioxide_ph</a>. Pressure and specific enthalpy are the states.</p>
<p>A fluid extends it, sets the constants and redeclares seven functions: props_ph, sat_p and the functions whose names begin with find_. They call the C functions of the fluid. Resources/python/make_fluid_tables.py makes the C header with its tables.</p>
<p>For a further fluid in a library of your own, the same script with the option <code>--new</code> makes the header and the package in one step and compares them with CoolProp. The fluid has to be a pure fluid of CoolProp with equations for viscosity and thermal conductivity. For some of them these equations hold in a part of the range only, and a few do not pass the comparison: then the script says so and writes no file. The help text of the script describes the call. The script needs Python with numpy, scipy and CoolProp, and a C compiler for the comparison; a model that uses the fluid needs none of these programs.</p>
<p>The run stops with a message when the state of a volume leaves the tables.</p>
<p>In OpenModelica a constant, a structural parameter or a state from fixed numbers cannot be calculated with these fluids; a state from parameters can.</p>
</html>"));
end PartialTabulatedTwoPhaseMedium;
