within TRANSFORM.Media.Fluids.R134a;
package R134a_ph "R134a with pressure and specific enthalpy as states, also from pressure and temperature close to saturation"

/*
Changed copy of Modelica.Media.R134a.R134a_ph, Modelica Standard Library 4.1.0. The original:

Copyright (c) 1998-2025, Modelica Association and contributors
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:
1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the
   documentation and/or other materials provided with the distribution.
3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products derived from this
   software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/
  extends Modelica.Media.Interfaces.PartialTwoPhaseMedium(
    ThermoStates=Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    mediumName="R134a_ph",
    substanceNames={"tetrafluoroethane"},
    singleState=false,
    SpecificEnthalpy(start=h_default, nominal=5.0e5),
    Density(start=4, nominal=500),
    AbsolutePressure(start=p_default, nominal=10e5),
    Temperature(start=T_default, nominal=350),
    smoothModel=false,
    onePhase=false,
    fluidConstants=r134aConstants,
    h_default=420e3);

  constant Boolean ph_explicit=true;
  constant Boolean dT_explicit=false;
  constant Modelica.Media.Interfaces.Types.FluidLimits[1] r134aLimits(
    each TMIN=169.85,
    each TMAX=455,
    each DMIN=0,
    each DMAX=1591.7,
    each PMIN=389.563789,
    each PMAX=7e7,
    each HMIN=0,
    each HMAX=0,
    each SMIN=0,
    each SMAX=0);

  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1]
    r134aConstants(
    each chemicalFormula="CF3CH2F",
    each structureFormula="1,1,1,2-tetrafluoroethane",
    each iupacName="tetrafluoroethane",
    each casRegistryNumber="811-97-2",
    each molarMass=Modelica.Media.R134a.R134aData.data.MM,
    each criticalMolarVolume=Modelica.Media.R134a.R134aData.data.MM/Modelica.Media.R134a.R134aData.data.DCRIT,
    each criticalTemperature=Modelica.Media.R134a.R134aData.data.TCRIT,
    each criticalPressure=Modelica.Media.R134a.R134aData.data.PCRIT,
    each triplePointTemperature=Modelica.Media.R134a.R134aData.data.TTRIPLE,
    each triplePointPressure=Modelica.Media.R134a.R134aData.data.PTRIPLE,
    each meltingPoint=172.15,
    each normalBoilingPoint=247.076,
    each acentricFactor=0.32684,
    each dipoleMoment=1.99,
    each hasCriticalData=true);

  redeclare record extends SaturationProperties
  end SaturationProperties;

  redeclare record extends ThermodynamicState "Thermodynamic state"
    SpecificEnthalpy h "Specific enthalpy";
    Density d "Density";
    Temperature T "Temperature";
    AbsolutePressure p "Pressure";

  end ThermodynamicState;

  redeclare replaceable model extends BaseProperties(
    h(stateSelect=StateSelect.prefer),
    d(stateSelect=StateSelect.default),
    T(stateSelect=StateSelect.default),
    p(stateSelect=StateSelect.prefer),
    sat(Tsat(start=273.0), psat(start=3.0e5))) "Base properties of R134a"
    Integer phase(
      min=0,
      max=2,
      start=1,
      fixed=false) "2 for two-phase, 1 for one-phase, 0 if not known";
    MassFraction quality "Quality of vapour";

  equation
    MM = Modelica.Media.R134a.R134aData.data.MM;
    phase = 0;

    T = temperature_ph(p, h);
    d = density_ph(p, h);
    sat.Tsat = saturationTemperature(p=p);
    sat.psat = p;
    quality = vapourQuality(state);

    u = h - p/d;
    R_s = Modelica.Media.R134a.R134aData.data.R_s;
    h = state.h;
    p = state.p;
    T = state.T;
    d = state.d;
    phase = state.phase;
  end BaseProperties;

  redeclare function extends setState_phX
    "Set state for pressure and specific enthalpy (X not used since single substance)"
  algorithm
    state := ThermodynamicState(
       // 0 (not known) with smoothModel: a change of phase starts no event
       phase=if smoothModel then 0 else (if ((h < bubbleEnthalpy(SaturationProperties(psat=p,Tsat=0)) or (h > dewEnthalpy(SaturationProperties(psat=p,Tsat=0)))
        or (p > Modelica.Media.R134a.R134aData.data.FPCRIT))) then 1 else 2), p=p, h=h, d=density_ph(p, h), T=temperature_ph(p, h));
    annotation (GenerateEvents=true, Inline=true, Documentation(info="<html>
<p>This function should be used by default in order to calculate the thermodynamic state record used as input by many functions.</p>
<p>
Example:
</p>
<blockquote><pre>
parameter Medium.AbsolutePressure p = 3e5;
parameter Medium.SpecificEnthalpy h = 4.2e5;

Medium.Density rho;

<strong>equation</strong>

rho = Medium.density(setState_phX(p, h, fill(0, Medium.nX)));
</pre></blockquote>
</html>",     revisions="<html>
<p>2020-01-20 Stefan Wischhusen: Converted into single line assignment for state record.</p>
</html>"));
  end setState_phX;

  redeclare function extends setState_dTX
    "Set state for density and temperature (X not used since single substance)"
  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    SI.SpecificHeatCapacity R_s "Specific gas constant";
    SaturationProperties sat "Saturation temperature and pressure";
    SI.Density dl "Liquid density";
    SI.Density dv "Vapor density";

  algorithm
    R_s := Modelica.Media.R134a.R134aData.data.R_s;
    sat := setSat_T(T);
    dl := bubbleDensity(sat);
    dv := dewDensity(sat);
    if d < dl and d > dv and T < Modelica.Media.R134a.R134aData.data.FTCRIT then
      f := Modelica.Media.Common.HelmholtzDerivs(
        d=d, T=T, R_s=R_s, delta=0, tau=0, f=0, fdelta=0,
        fdeltadelta=0, ftau=0, ftautau=0, fdeltatau=0);
      state.p := saturationPressure_sat(sat);
      state.h := (dl*dv/d*(dewEnthalpy(sat) - bubbleEnthalpy(sat))
                - dv*dewEnthalpy(sat) + dl*bubbleEnthalpy(sat))/(dl - dv);
      state.phase := 2;
    else
      f := f_R134a(d=d, T=T);
      state.p := d*R_s*T*f.delta*f.fdelta;
      state.h := R_s*T*(f.tau*f.ftau + f.delta*f.fdelta);
      state.phase := 1;
    end if;
    state.T := T;
    state.d := d;
    annotation (Documentation(revisions="<html>
<p>2019-12-20  Francesco Casella and Stefan Wischhusen: Two-phase calculation corrected.</p>
<p>2012-08-01  Stefan Wischhusen: Corrected passing-error of inputs.</p>
</html>", info="<html>
<p>Although the medium package is explicit for pressure and specific enthalpy, this function may be used in order to calculate the thermodynamic state record used as input by many functions. It will calculate the missing states:</p>
<ul>
<li>pressure</li>
<li>specific enthalpy</li>
</ul>
<p>
Example:
</p>
<blockquote><pre>
parameter Medium.Density d = 4;
parameter Medium.Temperature T = 298;

Medium.SpecificEntropy s;

<strong>equation</strong>

s = Medium.specificEntropy(setState_dTX(d, T, fill(0, Medium.nX)));
</pre></blockquote>

</html>"));
  end setState_dTX;

  redeclare function extends setState_psX
    "Set state for pressure and specific entropy (X not used since single substance)"

  algorithm
    state := ThermodynamicState(
            phase=getPhase_ps(p, s),
            p=p,
            h=hofps(p, s),
            d=density_ph(p, hofps(p, s)),
            T=temperature_ph(p, hofps(p, s)));

    annotation (Inline=true, Documentation(info="<html>
<p>This function may be used in order to calculate the thermodynamic state record used as input by many functions. It will calculate the missing states:</p>
<ul>
<li>density</li>
<li>pressure</li>
<li>specific enthalpy</li>
</ul>
<p>
Example:
</p>
<blockquote><pre>
parameter Medium.AbsolutePressure p = 3e5;
parameter Medium.SpecificEntropy s = 1.7e3;

Medium.SpecificEnthalpy h;

<strong>equation</strong>

h = Medium.specificEnthalpy(setState_psX(p, s, fill(0, Medium.nX)));
</pre></blockquote>
</html>", revisions="<html>
<p>2020-02-05 Stefan Wischhusen: Added missing property calculation for d and T.</p>
</html>"));
  end setState_psX;

  redeclare function extends setState_pTX
    "Set state for pressure and temperature (X not used since single substance)"

  protected
      SI.Pressure delp=1.0e-2
      "Relative error in p in iteration";

  algorithm
    state := ThermodynamicState(
            d=dofpT(p, T, delp),
            T=T,
            h=hofpT(p, T, delp),
            p=p,
            phase=1);
    annotation (Inline=true, Documentation(info="<html>
<p>This function should be used by default in order to calculate the thermodynamic state record used as input by many functions.</p>
<p>
Example:
</p>
<blockquote><pre>
parameter Medium.AbsolutePressure p = 3e5;
parameter Medium.Temperature T = 290;

Medium.Density rho;

<strong>equation</strong>

rho = Medium.density(setState_pTX(p, T, fill(0, Medium.nX)));
</pre></blockquote>
<p>
Please note, that in contrast to setState_phX, setState_dTX and setState_psX this function can not calculate properties in the two-phase region since pressure and temperature are dependent variables. The state is liquid up to the saturation temperature and at it, and vapor above it.
</p>
</html>"));
  end setState_pTX;

  redeclare function extends setBubbleState
    "Return the thermodynamic state on the bubble line"
  algorithm
    if sat.psat < Modelica.Media.R134a.R134aData.data.FPCRIT then
      state.phase := phase;
      state.p := sat.psat;
      state.T := saturationTemperature(sat.psat);
      state.d := bubbleDensity(sat);
      state.h := bubbleEnthalpy(sat);
    else
      assert(sat.psat < Modelica.Media.R134a.R134aData.data.FPCRIT,
        "Function setBubbleState is only valid in two-phase regime");
    end if;
    annotation (Documentation(info="<html>
<p>This function shall be used in order to calculate the thermodynamic state record for the liquid phase boundary. It requires the saturation record as input which can be determined by both functions setSat_p and setSat_T:
</p>
<p>
Example:
</p>
<blockquote><pre>
Medium.AbsolutePressure p=3e5;
// Viscosity on the liquid phase boundary
SI.DynamicViscosity eta_liq;

equation

eta_liq = Medium.DynamicViscosity(Medium.setBubbleState(Medium.setSat_p(p)));
</pre></blockquote>

<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end setBubbleState;

  redeclare function extends setDewState
    "Return the thermodynamic state on the dew line"
  algorithm
    if sat.psat < Modelica.Media.R134a.R134aData.data.FPCRIT then
      state.phase := phase;
      state.p := sat.psat;
      state.T := saturationTemperature(sat.psat);
      state.d := dewDensity(sat);
      state.h := dewEnthalpy(sat);
    else
      assert(sat.psat < Modelica.Media.R134a.R134aData.data.FPCRIT,
        "Function setDewState is only valid in two-phase regime");
    end if;
    annotation (Documentation(info="<html>
<p>This function shall be used in order to calculate the thermodynamic state record for the vapor phase boundary. It requires the saturation record as input which can be determined by both functions setSat_p and setSat_T:
</p>
<p>
Example:
</p>
<blockquote><pre>
Medium.AbsolutePressure p=3e5;
// Viscosity on the vapor phase boundary
SI.DynamicViscosity eta_vap;

equation

eta_vap = Medium.DynamicViscosity(Medium.setBubbleState(Medium.setSat_p(p)));
</pre></blockquote>

<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end setDewState;

  redeclare function density_ph
    "Density as function of pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Integer phase=0 "2 for two-phase, 1 for one-phase, 0 if not known";
    output Density d "Density";

  algorithm
    d := rho_props_ph(
          p,
          h,
          derivsOf_ph(
            p,
            h,
            getPhase_ph(p, h)));

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the density of R134a from the state variables p (absolute pressure) and h (specific enthalpy). The density is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>

<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)d-Diagram-R134a.png\"/></div>

</html>"));
  end density_ph;

  redeclare function extends density
    "Density as function of pressure and specific enthalpy | use setState_phX function for input"

  algorithm
    d := state.d;

    annotation (Inline=true, Documentation(info="<html>
<p>
This function calculates the density of R134a from the state record
(e.g., use setState_phX function for input). The density is modelled
by the fundamental equation of state of Tillner-Roth and Baehr (1994).
</p>

<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)d-Diagram-R134a.png\"/></div>
</html>"));
  end density;

  redeclare function temperature_ph
    "Temperature as function of pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Integer phase=0 "2 for two-phase, 1 for one-phase, 0 if not known";
    output Temperature T "Temperature";

  algorithm
    T := T_props_ph(
          p,
          h,
          derivsOf_ph(
            p,
            h,
            getPhase_ph(p, h)));

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the Kelvin temperature of R134a from the state variables p (absolute pressure) and h (specific enthalpy). The temperature is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>

<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)h-Diagram-R134a.png\"/></div>

</html>"));
  end temperature_ph;

  redeclare function extends temperature
    "Temperature as function of pressure and specific enthalpy | use setState_phX function for input"

  algorithm
    T := state.T;

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the Kelvin temperature of R134a from the state record (e.g., use setState_phX function for input). The temperature is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)h-Diagram-R134a.png\"/></div>
</html>"));
  end temperature;

  redeclare function extends pressure "Pressure w.r.t. thermodynamic state"
  algorithm
    p := state.p;
    annotation (Inline=true, Documentation(info="<html>
<p>This function is included for the sake of completeness.</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)h-Diagram-R134a.png\"/></div>
</html>"));
  end pressure;

  redeclare function extends specificInternalEnergy
    "Specific internal energy w.r.t. thermodynamic state"
  algorithm
    u := specificEnthalpy(state) - pressure(state)/density(state);

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific internal energy of R134a from the state record (e.g., use setState_phX function for input). The specific internal energy is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)u-Diagram-R134a.png\"/></div>

</html>"));
  end specificInternalEnergy;

  redeclare function extends specificEnthalpy
    "Specific enthalpy w.r.t. thermodynamic state | use setState_phX function for input"

  algorithm
    h := state.h;

    annotation (Inline=true, Documentation(info="<html>
<p>This function is included for the sake of completeness.</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)h-Diagram-R134a.png\"/></div>
</html>"));
  end specificEnthalpy;

  redeclare function extends specificEntropy
    "Specific entropy w.r.t. thermodynamic state | use setState_phX function for input if necessary"

  algorithm
    s := sofph(state.p, state.h, state.d, state.T);

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the specific entropy of R134a from the state record (e.g., use setState_phX function for input). The specific entropy is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)s-Diagram-R134a.png\"/></div>
</html>"));
  end specificEntropy;

  redeclare function extends saturationTemperature
    "Saturation temperature in two-phase region"

  protected
    constant Real T_coef[:, :]=Modelica.Media.R134a.R134aData.Tcoef
      "Coefficients of cubic spline for Tsat(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := p/Modelica.Media.R134a.R134aData.data.FPCRIT;
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    T := Modelica.Media.R134a.Common.CubicSplineEval(localx, T_coef[int, :]);

    // annotation(smoothOrder=5);
    annotation (derivative=saturationTemperature_der_p, Documentation(info="<html>
<p>This function calculates the saturation temperature of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)Tsat-Diagram-R134a.png\"/></div>
</html>"));
  end saturationTemperature;

  redeclare function extends saturationTemperature_derp
    "Derivative of saturation temperature in two-phase region"

  protected
    constant Real T_coef[:, :]=Modelica.Media.R134a.R134aData.Tcoef
      "Coefficients of cubic spline for Tsat(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := p/Modelica.Media.R134a.R134aData.data.FPCRIT;
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dTp := Modelica.Media.R134a.Common.CubicSplineDerEval(localx, T_coef[int, :])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of saturation temperature of R134a with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.saturationTemperature\"> saturatuionTemperature</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end saturationTemperature_derp;

  function saturationTemperature_der_p
    "Time derivative of saturation temperature in two-phase region"
    extends Modelica.Icons.Function;

    input SI.AbsolutePressure p "Pressure";
    input Real der_p "Time derivative of pressure";
    output Real der_Tsat "Time derivative of saturation temperature";
  protected
    constant Real T_coef[:, :]=Modelica.Media.R134a.R134aData.Tcoef
      "Coefficients of cubic spline for Tsat(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := p/Modelica.Media.R134a.R134aData.data.FPCRIT;
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_Tsat := Modelica.Media.R134a.Common.CubicSplineDerEval(localx, T_coef[int, :])/Modelica.Media.R134a.R134aData.data.FPCRIT
      *der_p;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of saturation temperature of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.saturationTemperature\"> saturatuionTemperature</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end saturationTemperature_der_p;

  redeclare function extends bubbleDensity
    "Density of liquid phase w.r.t. saturation pressure | use setSat_p function for input"

  protected
    constant Real dl_coef[:, :]=Modelica.Media.R134a.R134aData.dlcoef
      "Coefficients of cubic spline for d_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dl := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dl_coef[int, 1
      :4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dBubbleDensity_dPressure_der_sat, Documentation(
          info="<html>
<p>This function calculates the liquid phase density of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end bubbleDensity;

  redeclare function extends dBubbleDensity_dPressure
    "Derivative of liquid density in two-phase region w.r.t. pressure"

  protected
    constant Real dl_coef[:, :]=Modelica.Media.R134a.R134aData.dlcoef
      "Coefficients of cubic spline for d_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    ddldp := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, dl_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of liquid density of R134a in the two-phase region with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleDensity\"> bubbleDensity</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleDensity_dPressure;

  function dBubbleDensity_dPressure_der_sat
    "Time derivative of liquid density in two-phase region w.r.t. pressure"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_ddldp
      "Time derivative of liquid density in two-phase region w.r.t. pressure";
  protected
    constant Real dl_coef[:, :]=Modelica.Media.R134a.R134aData.dlcoef
      "Coefficients of cubic spline for d_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_ddldp := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      dl_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of liquid density of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleDensity\"> bubbleDensity</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleDensity_dPressure_der_sat;

  redeclare function extends dewDensity
    "Density of vapor phase w.r.t. saturation pressure | use setSat_p function for input"

  protected
    constant Real dv_coef[:, :]=Modelica.Media.R134a.R134aData.dvcoef
      "Coefficients of cubic spline for d_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dv := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dv_coef[int, 1
      :4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dDewDensity_dPressure_der_sat, Documentation(info="<html>
<p>This function calculates the vapor phase density of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dewDensity;

  redeclare function extends dDewDensity_dPressure
    "Derivative of vapor density in two-phase region w.r.t. pressure"

  protected
    constant Real dv_coef[:, :]=Modelica.Media.R134a.R134aData.dvcoef
      "Coefficients of cubic spline for d_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    ddvdp := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, dv_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of vapor density of R134a in two-phase region with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewDensity\"> dewDensity</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewDensity_dPressure;

  function dDewDensity_dPressure_der_sat
    "Time derivative of vapor density in two-phase region w.r.t. pressure"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_ddvdp
      "Time derivative of vapor density in two-phase region w.r.t. pressure";
  protected
    constant Real dv_coef[:, :]=Modelica.Media.R134a.R134aData.dvcoef
      "Coefficients of cubic spline for d_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_ddvdp := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      dv_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of vapor density of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewDensity\"> dewDensity</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewDensity_dPressure_der_sat;

  redeclare function extends bubbleEnthalpy
    "Specific enthalpy of liquid phase w.r.t. saturation pressure | use setSat_p function for input"

  protected
    constant Real hl_coef[:, :]=Modelica.Media.R134a.R134aData.hlcoef
      "Coefficients of cubic spline for h_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    hl := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, hl_coef[int, 1:
      4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dBubbleEnthalpy_dPressure_der_sat, Documentation(
          info="<html>
<p>This function calculates the liquid phase enthalpy of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end bubbleEnthalpy;

  redeclare function extends dBubbleEnthalpy_dPressure
    "Derivative of liquid specific enthalpy in two-phase region w.r.t. pressure"

  protected
    constant Real hl_coef[:, :]=Modelica.Media.R134a.R134aData.hlcoef
      "Coefficients of cubic spline for h_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dhldp := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, hl_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of liquid enthalpy of R134a with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleEnthalpy\"> bubbleEnthalpy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleEnthalpy_dPressure;

  function dBubbleEnthalpy_dPressure_der_sat
    "Time derivative of liquid specific enthalpy in two-phase region w.r.t. pressure"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_dhldp
      "Time derivative of liquid specific enthalpy in two-phase region w.r.t. pressure";
  protected
    constant Real hl_coef[:, :]=Modelica.Media.R134a.R134aData.hlcoef
      "Coefficients of cubic spline for h_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_dhldp := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      hl_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of liquid specific enthalpy of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleEnthalpy\"> bubbleEnthalpy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleEnthalpy_dPressure_der_sat;

  redeclare function extends dewEnthalpy
    "Specific enthalpy of vapor phase w.r.t. saturation pressure | use setSat_p function for input"

  protected
    constant Real hv_coef[:, :]=Modelica.Media.R134a.R134aData.hvcoef
      "Coefficients of cubic spline for h_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    hv := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, hv_coef[int, 1:
      4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dDewEnthalpy_dPressure_der_sat, Documentation(info=
           "<html>
<p>This function calculates the vapor phase enthalpy of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dewEnthalpy;

  redeclare function extends dDewEnthalpy_dPressure
    "Derivative of vapor specific enthalpy in two-phase region w.r.t. pressure"

  protected
    constant Real hv_coef[:, :]=Modelica.Media.R134a.R134aData.hvcoef
      "Coefficients of cubic spline for h_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dhvdp := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, hv_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of vapor enthalpy of R134a in the two-phase region with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewEnthalpy\"> dewEnthalpy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewEnthalpy_dPressure;

  function dDewEnthalpy_dPressure_der_sat
    "Time derivative of vapor specific enthalpy in two-phase region w.r.t. pressure"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_dhvdp
      "Derivative of vapor specific enthalpy in two-phase region w.r.t. pressure";
  protected
    constant Real hv_coef[:, :]=Modelica.Media.R134a.R134aData.hvcoef
      "Coefficients of cubic spline for h_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_dhvdp := Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      hv_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of vapor enthalpy of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewEnthalpy\"> dewEnthalpy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewEnthalpy_dPressure_der_sat;

  redeclare function extends dewEntropy
    "Specific entropy of vapor phase w.r.t. saturation pressure | use setSat_p function for input"

  protected
    constant Real sv_coef[:, :]=Modelica.Media.R134a.R134aData.svcoef
      "Coefficients of cubic spline for s_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    sv := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, sv_coef[int, 1:
      4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dDewEntropy_dPressure_der_sat, Documentation(info="<html>
<p>This function calculates the vapor phase entropy of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dewEntropy;

  function dDewEntropy_dPressure
    "Derivative of vapor specific entropy in two-phase region w.r.t. pressure | use setState_phX function for input"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    output Real dsvdp
      "Derivative of vapor specific entropy in two-phase region w.r.t. pressure";
  protected
    constant Real sv_coef[:, :]=Modelica.Media.R134a.R134aData.svcoef
      "Coefficients of cubic spline for s_vap(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dsvdp := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, sv_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of vapor entropy of R134a with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewEntropy\"> dewEntropy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewEntropy_dPressure;

  function dDewEntropy_dPressure_der_sat
    "Time derivative of vapor specific entropy in two-phase region w.r.t. pressure | use setState_phX function for input"
    extends Modelica.Icons.Function;

    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_dsvdp
      "Derivative of vapor specific entropy in two-phase region w.r.t. pressure";
  protected
    constant Real sv_coef[:, :]=Modelica.Media.R134a.R134aData.svcoef
      "Coefficients of cubic spline for s_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_dsvdp := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      sv_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of vapor specific entropy of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.dewEntropy\"> dewEntropy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dDewEntropy_dPressure_der_sat;

  redeclare function extends bubbleEntropy
    "Specific entropy of liquid phase w.r.t. saturation pressure | use setSat_p function for input"
  protected
    constant Real sl_coef[:, :]=Modelica.Media.R134a.R134aData.slcoef
      "Coefficients of cubic spline for s_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    sl := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, sl_coef[int, 1:
      4]);

    // annotation(smoothOrder=5);
    annotation (derivative=dBubbleEntropy_dPressure_der_sat, Documentation(
          info="<html>
<p>This function calculates the liquid phase entropy of R134a from the state variable p (absolute pressure). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from
the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end bubbleEntropy;

  function dBubbleEntropy_dPressure
    "Derivative of liquid specific entropy in two-phase region w.r.t. pressure | use setState_phX function for input"
    extends Modelica.Icons.Function;
    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    output Real dsldp
      "Derivative of liquid specific entropy in two-phase region w.r.t. pressure";
  protected
    constant Real sl_coef[:, :]=Modelica.Media.R134a.R134aData.slcoef
      "Coefficients of cubic spline for s_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    dsldp := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx, sl_coef[
      int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT;

    annotation (Documentation(info="<html>
<p>This function calculates the derivative of liquid entropy of R134a with regard to the state variable p (absolute pressure). The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleEntropy\"> bubbleEntropy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleEntropy_dPressure;

  function dBubbleEntropy_dPressure_der_sat
    "Time derivative of liquid specific entropy in two-phase region w.r.t. pressure | use setState_phX function for input"
    extends Modelica.Icons.Function;
    input SaturationProperties sat
      "Saturation properties | pressure is used for interpolation";
    input SaturationProperties der_sat "Derivative of saturation properties";
    output Real der_dsldp
      "Derivative of liquid specific entropy in two-phase region w.r.t. pressure";
  protected
    constant Real sl_coef[:, :]=Modelica.Media.R134a.R134aData.slcoef
      "Coefficients of cubic spline for s_liq(p)";
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    pred := min(sat.psat/Modelica.Media.R134a.R134aData.data.FPCRIT, 1.0);
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    der_dsldp := Modelica.Media.R134a.R134aData.data.SCRIT*Modelica.Media.R134a.Common.CubicSplineDerEval(localx,
      sl_coef[int, 1:4])/Modelica.Media.R134a.R134aData.data.FPCRIT*der_sat.psat;

    annotation (Documentation(info="<html>
<p>This function calculates the time derivative of liquid specific entropy of R134a with regard to the time derivative of p. The non-derivative function is <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleEntropy\"> bubbleEntropy</a>.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
</html>"));
  end dBubbleEntropy_dPressure_der_sat;

  redeclare function extends saturationPressure
    "Saturation pressure w.r.t. temperature"

  protected
    constant Real pt_coef[:, :]=Modelica.Media.R134a.R134aData.ptcoef
      "Coefficients of cubic spline for psat(T)";
    constant Real T_breaks[:]=Modelica.Media.R134a.R134aData.Tbreaks
      "Grid points of reduced pressure";
    Real Tred "Reduced temperature";
    Integer int "Interval number";
    Integer error "Interval for spline interpolation not found";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
  algorithm
    Tred := T/Modelica.Media.R134a.R134aData.data.FTCRIT;
    (int,error) := Modelica.Media.R134a.Common.FindInterval(Tred, T_breaks);
    localx := Tred - T_breaks[int];
    p := Modelica.Media.R134a.R134aData.data.FPCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, pt_coef[int, :]);

    annotation (smoothOrder=5, Documentation(info="<html>
<p>This function calculates the saturation pressure of R134a from the state variable T (temperature). It is modelled by cubic splines which are fitted with non-equidistant grid points derived from the fundamental equation of state of Tillner-Roth and Baehr (1994) and the Maxwell criteria.
</p>
<h4> Restrictions</h4>
<p>It is only valid in the two-phase region (i.e., p<sub>triple</sub> &le; p &le; p<sub>crit</sub> ).
</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)Tsat-Diagram-R134a.png\"/></div>
</html>"));
  end saturationPressure;

  redeclare function extends specificHeatCapacityCp
    "Specific heat capacity at constant pressure | turns infinite in two-phase region! | use setState_phX function for input"

  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";

  algorithm
    f := f_R134a(state.d, state.T);
    cp := if getPhase_ph(state.p, state.h) == 2 then 0 else Modelica.Media.R134a.R134aData.R_s*(-f.tau
      *f.tau*f.ftautau + (f.delta*f.fdelta - f.delta*f.tau*f.fdeltatau)^2/(2*
      f.delta*f.fdelta + f.delta*f.delta*f.fdeltadelta));

    annotation (Documentation(info="<html>
<p>This function calculates the specific heat capacity of R134a at <strong>constant pressure</strong> from the state record (e.g., use setState_phX function for input). The specific heat capacity is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)cp-Diagram-R134a.png\"/></div>
</html>"));
  end specificHeatCapacityCp;

  redeclare function extends specificHeatCapacityCv
    "Specific heat capacity at constant volume | use setState_phX function for input"

  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties liq "Properties on liquid phase boundary";
    SaturationProperties sat "Saturation temperature and pressure";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties vap "Properties on vapor phase boundary";

    SI.MassFraction x "Vapor quality";

  algorithm
    if getPhase_ph(state.p, state.h) == 2 then
      sat.psat := state.p;
      sat.Tsat := saturationTemperature(state.p);
      liq := R134a_liqofdT(T=state.T);
      vap := R134a_vapofdT(T=state.T);
      x := if liq.h <> vap.h then (state.h - liq.h)/(vap.h - liq.h) else if
        state.h >= vap.h then 1 else 0;
      cv := Modelica.Media.R134a.Common.cv2Phase(
            liq=liq,
            vap=vap,
            x=x,
            T=state.T,
            p=state.p);
    else
      f := f_R134a(state.d, state.T);
      cv := Modelica.Media.R134a.R134aData.R_s*(-f.tau*f.tau*f.ftautau);
    end if;

    annotation (Documentation(info="<html>
<p>This function calculates the specific heat capacity of R134a at <strong>constant volume</strong> from the state record (e.g., use setState_phX function for input). The specific heat capacity is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<p>
Please note, that the function can also be called in the two-phase region, but the output is not continuous for a phase transition (see Tillner-Roth and Baehr, 1994). Values in two-phase region are considerably higher than in one-phase domain. The following figure just shows one-phase properties.
</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)cv-Diagram-R134a.png\"/></div>
</html>"));
  end specificHeatCapacityCv;

  redeclare function extends dynamicViscosity
    "Dynamic viscosity w.r.t. temperature and density | use setState_phX function for input"

  protected
    Real omega_log "Log of collision integral";
    Real omega "Collision integral";

    constant Real K=0.021357 "Constant for low density term eta_star";
    constant SI.Length sigma=0.50647e-09 "Hard-sphere diameter";
    constant SI.Temperature epsilon_k=288.82 "Empirical factor";
    constant Real a[5]={2.218816e-01,-5.079322e-01,1.285776e-01,-8.328165e-02,
        -2.713173e-02} "Coefficients for term of collision integral";
    constant Real b[13]={-1.7999496,4.6692621e+01,-5.3460794e+02,
        3.3604074e+03,-1.3019164e+04,3.3414230e+04,-5.8711743e+04,
        7.1426686e+04,-5.9834012e+04,3.3652741e+04,-1.2027350e+04,
        2.4348205e+03,-2.0807957e+02}
      "Coefficients for term of 2nd viscosity virial coefficient";
    constant Real c[6]={-0.331249e-01,-0.468509e-03,0.156983,3.073830,-0.306398,
        0.215221} "Coefficients for term of residual viscosity";
    constant Real DCRIT_mol=4.9788 "Critical density in mol/l";
    Real d_red "Reduced density";
    Real B_eta "2nd viscosity virial coeff.";
    Real E "Temperature contribution to residual viscosity";
    Real eta_res "Residual part";
    Real eta_star "Dilute part";

  algorithm
    omega_log := 0;
    for i in 1:5 loop
      omega_log := omega_log + a[i]*(Modelica.Math.log(state.T/epsilon_k))^(i
         - 1);
    end for;
    omega := Modelica.Math.exp(omega_log);
    eta_star := (K*sqrt(Modelica.Media.R134a.R134aData.data.MM*1000))/((sigma*1e+09)^2*omega)*sqrt(
      state.T);

    d_red := state.d/Modelica.Media.R134a.R134aData.data.DCRIT;
    E := 1 + c[3]*state.T/Modelica.Media.R134a.R134aData.data.TCRIT;
    B_eta := 0;
    for i in 1:13 loop
      B_eta := B_eta + b[i]*(sqrt(state.T/epsilon_k))^(i - 1);
    end for;
    B_eta := B_eta*602.2137*(sigma)^3*DCRIT_mol;

    eta_res := (c[1] + B_eta*eta_star)*d_red + c[2]*d_red^2 + (c[5] + c[6]*
      d_red)/(c[4]*E - d_red) - c[5]/(c[4]*E);

    eta := (eta_star + eta_res*1e3)*1e-06;

    annotation (Documentation(info="<html>
<p>This function calculates the dynamic viscosity of R134a from the state record (e.g., use setState_phX function for input). The dynamic viscosity is modelled by the corresponding states method of Klein, McLinden and Laesecke (1997).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
<h4>References</h4>
<dl><dt>Klein, McLinden and Laesecke: </dt>
<dd><strong>An improved extended corresponding states method for estimation of viscosity of pure refrigerants and mixtures</strong>.
Int. J. Refrig., Vol. 20, No.3, pp. 208-217, 1997.</dd>
</dl>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)eta-Diagram-R134a.png\"/></div>
</html>"));
  end dynamicViscosity;

  redeclare function extends thermalConductivity
    "Thermal conductivity w.r.t. thermodynamic state | use setState_phX function for input"

  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    Modelica.Media.Common.HelmholtzDerivs f_ref
      "Helmholtz derivatives for reference state";
    SI.ThermalConductivity lambda_dg
      "Dilute gas contribution to lambda";
    Modelica.Media.R134a.R134aData.CoeffsThermalConductivity coeff
      "Coefficients of thermal conductivity model";
    SI.ThermalConductivity lambda_reduced "Reduced lambda";
    SI.ThermalConductivity lambda_crit
      "Enhancement of lambda in the critical region";
    SI.ThermalConductivity chi_star "Correlation length";
    SI.ThermalConductivity chi_star_ref "Correlation length";
    SI.ThermalConductivity delta_chi "Chi_star - chi_star_ref";
    Real rho_molar "Molar density [mol/l]";
    Real dddp "Derivative of density w.r.t. pressure";
    Real dddp_ref "Derivative of density w.r.t. pressure for reference state";
    SI.Length xi "Correlation length";
    SI.SpecificHeatCapacity cp
      "Specific heat capacity at constant pressure";
    SI.SpecificHeatCapacity cv
      "Specific heat capacity at constant volume";
    SI.DynamicViscosity eta "Dynamic viscosity";
    SI.ThermalConductivity omega "Crossover function";
    SI.ThermalConductivity omega_0 "Crossover function";

  algorithm
    f := f_R134a(state.d, state.T);
    f_ref := f_R134a(state.d, coeff.T_ref);

    // dilute gas contribution
    lambda_dg := coeff.a_0 + coeff.a_1*state.T;

    // reduced lambda
    rho_molar := state.d/(Modelica.Media.R134a.R134aData.data.MM*1000);
    // [mol/L]
    lambda_reduced := 0;
    for i in 1:4 loop
      lambda_reduced := lambda_reduced + coeff.b[i]*(rho_molar/coeff.rho_crit)
        ^i;
    end for;
    lambda_reduced := lambda_reduced*coeff.lambda_reducing;

    // critical lambda
    dddp := 1/(f.R_s*f.T*f.delta*(2.0*f.fdelta + f.delta*f.fdeltadelta));
    chi_star := state.d*coeff.p_crit*1e3/((coeff.rho_crit*Modelica.Media.R134a.R134aData.data.MM*
      1000)^2)*dddp;
    dddp_ref := 1/(f_ref.R_s*f_ref.T*f_ref.delta*(2.0*f_ref.fdelta + f_ref.delta
      *f_ref.fdeltadelta));
    chi_star_ref := state.d*coeff.p_crit*1e3/((coeff.rho_crit*Modelica.Media.R134a.R134aData.data.MM
      *1000)^2)*dddp_ref;
    delta_chi := max(1e-10, (chi_star - chi_star_ref));
    xi := coeff.xi_0*(1/coeff.GAMMA*(delta_chi))^(coeff.nu/coeff.gamma);
    cp := Modelica.Media.R134a.R134aData.data.R_s*(-f.tau*f.tau*f.ftautau + (f.delta*f.fdelta - f.delta
      *f.tau*f.fdeltatau)^2/(2*f.delta*f.fdelta + f.delta*f.delta*f.fdeltadelta));
    eta := dynamicViscosity(state=state);
    cv := specificHeatCapacityCv(state=state);
    omega := 2/Modelica.Constants.pi*(((cp - cv)/cp)*Modelica.Math.atan(coeff.q_d
      *xi) + cv/cp*coeff.q_d*xi);
    omega_0 := 2/Modelica.Constants.pi*(1 - Modelica.Math.exp(-1/((coeff.q_d*
      xi)^(-1) + 1/3*(coeff.q_d*xi*coeff.rho_crit/(state.d/(Modelica.Media.R134a.R134aData.data.MM
      *1000)))^2)));
    lambda_crit := state.d*cp*(1.03*Modelica.Constants.k*state.T)/(6*Modelica.Constants.pi
      *eta*xi)*(omega - omega_0);

    // conclusion
    lambda := max(lambda_dg + lambda_reduced + lambda_crit, 1e-8);

    annotation (Documentation(info="<html>
<p>This function calculates the thermal conductivity of R134a from the state record (e.g., use setState_phX function for input). The thermal conductivity is modelled by the corresponding states model of McLinden, Klein. and Perkins (2000).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
<h4>References</h4>
<dl><dt>McLinden, Klein. and Perkins: </dt>
<dd><strong>An extended corresponding states model for the thermal conductivity
of refrigerants and refrigerant mixtures</strong>.
Int. J. Refrig., 23 (2000) 43-63.</dd>
</dl>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)lambda-Diagram-R134a.png\"/></div>
</html>"));
  end thermalConductivity;

  redeclare function extends surfaceTension
    "Surface tension as a function of temperature (below critical point)"

  protected
    Real tau "Reduced temperature";
    Modelica.Media.R134a.R134aData.CoeffsSurfaceTension coeff "Polynomial coefficients";
    SI.Temperature Tc=374.21 "Critical temperature";

  algorithm
    if sat.Tsat > Tc then
      tau := 0.0;
      sigma := 0.0;
    else
      tau := 1.0 - sat.Tsat/Tc;
      sigma := 0.0;
      for i in 1:coeff.nterm loop
        sigma := sigma + coeff.sigmak[i]*tau^coeff.sigexp[i];
      end for;
    end if;

    annotation (Documentation(info="<html>
<p>This function calculates the surface tension of R134a from the saturation record (e.g., use setSat_T function for input). The property is modelled by an approach of Okada and Higashi (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in two-phase region.
</p>
<h4>References</h4>
<dl><dt>Okada and Higashi: </dt>
<dd><strong>Surface tension correlation of HFC-134a and HCFC-123</strong>.
Proceedings of the Joint Meeting of IIR Commissions B1, B2, E1, and E2, Padua, Italy, pp. 541-548, 1994.</dd>
</dl>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/Tsigma-Diagram-R134a.png\"/></div>
</html>"));
  end surfaceTension;

  redeclare function extends velocityOfSound
    "Velocity of sound w.r.t. thermodynamic state (only valid for one-phase)"
  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm

    if getPhase_ph(state.p, state.h) == 2 then
      a := 0;
      // assert(getPhase_ph(state.p, state.h)==1, "Function for velocity of sound is only valid for one-phase regime!");
    else
      f := f_R134a(state.d, state.T);
      a := abs(Modelica.Media.R134a.R134aData.data.R_s*state.T*(2*f.delta*f.fdelta + f.delta*f.delta
        *f.fdeltadelta - ((f.delta*f.fdelta - f.delta*f.tau*f.fdeltatau)*(f.delta
        *f.fdelta - f.delta*f.tau*f.fdeltatau))/(f.tau*f.tau*f.ftautau)))^0.5;
    end if;
    annotation (Documentation(info="<html>
<p>This function calculates the velocity of sound of R134a from the state record (e.g., use setState_phX function for input). The velocity of sound is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
<div><img src=\"modelica://Modelica/Resources/Images/Media/R134a/log(p)a-Diagram-R134a.png\"/></div>
</html>"));
  end velocityOfSound;

  redeclare function extends isothermalCompressibility
    "Isothermal compressibility w.r.t. thermodynamic state (only valid for one-phase)"
  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm
    if getPhase_ph(state.p, state.h) == 2 then
      kappa := 0;
      // assert(getPhase_ph(state.p, state.h)==1, "Function for isothermal compressibility is only valid for one-phase regime!");
    else
      f := f_R134a(state.d, state.T);
      kappa := 1/(state.d*Modelica.Media.R134a.R134aData.data.R_s*state.T*f.delta*(2.0*f.fdelta + f.delta
        *f.fdeltadelta));
    end if;
    annotation (Documentation(info="<html>
<p>This function calculates the isothermal compressibility of R134a from the state record (e.g., use setState_phX function for input). The isothermal compressibility is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
</html>"));
  end isothermalCompressibility;

  redeclare function extends isobaricExpansionCoefficient
    "Isobaric expansion coefficient w.r.t. thermodynamic state (only valid for one-phase)"
  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm
    if getPhase_ph(state.p, state.h) == 2 then
      beta := 0;
      // assert(getPhase_ph(state.p, state.h)==1, "Function for isobaric expansion coefficient is only valid for one-phase regime!");
    else
      f := f_R134a(state.d, state.T);
      beta := Modelica.Media.R134a.R134aData.data.R_s*state.d*f.delta*(f.fdelta - f.tau*f.fdeltatau)
        *isothermalCompressibility(state);
    end if;
    annotation (Documentation(info="<html>
<p>This function calculates the isobaric expansion coefficient of R134a from the state record (e.g., use setState_phX function for input). The isobaric expansion coefficient is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
</html>"));
  end isobaricExpansionCoefficient;

  redeclare function extends isentropicExponent
    "Isentropic exponent gamma w.r.t. thermodynamic state | not defined in two-phase region | use setState_phX function for input"

  algorithm
    gamma := density(state)/(if pressure(state) > 1e-6 then pressure(state)
       else 1e-6)*velocityOfSound(state)^2;

    annotation (Inline=true, Documentation(info="<html>
<p>This function calculates the isentropic exponent of R134a from the state record (e.g., use setState_phX function for input). The isentropic exponent is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).</p>
<h4> Restrictions</h4>
<p>This property is only defined in one-phase region.
</p>
</html>"));
  end isentropicExponent;

  redeclare function extends specificGibbsEnergy
    "Specific gibbs energy w.r.t. thermodynamic state"
  algorithm
    g := state.h - state.T*specificEntropy(state);
    annotation (Documentation(info="<html>
<p>This function calculates the specific Gibbs energy of R134a from the state record (e.g., use setState_phX function for input). The isentropic exponent is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).
</p>
</html>"));
  end specificGibbsEnergy;

  redeclare function extends specificHelmholtzEnergy
    "Helmholtz energy w.r.t. thermodynamic state"
  algorithm
    f := state.h - state.p/state.d - state.T*specificEntropy(state);
    annotation (Documentation(info="<html>
<p>This function calculates the specific Helmholtz energy of R134a from the state record (e.g., use setState_phX function for input). The Helmholtz energy is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994).
</p>
</html>"));
  end specificHelmholtzEnergy;

  redeclare function extends density_derh_p
    "Density derivative by specific enthalpy | use setState_phX function for input"

  protected
    Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs
      "Inverse derivatives for density and temperature";

  algorithm
    derivs := derivsOf_ph(
          state.p,
          state.h,
          getPhase_ph(p=state.p, h=state.h));
    ddhp := if getPhase_ph(p=state.p, h=state.h) == 2 then -state.d*state.d/(
      derivs.dpT*state.T) else -state.d*state.d*derivs.pt/(state.d*state.d*
      derivs.pd*derivs.cv + state.T*derivs.pt^2);

    annotation (Documentation(info="<html>
<p>This function calculates the density derivative w.r.t. specific enthalpy at constant pressure of R134a (e.g., use setState_phX function for input). The derivative is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994). It can be used for manual state transformations (e.g. from density to specific enthalpy).
</p>
</html>"));
  end density_derh_p;

  redeclare function extends density_derp_h
    "Density derivative by pressure | use setState_phX function for input"

  protected
    Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs
      "Inverse derivatives for density and temperature";

  algorithm
    derivs := derivsOf_ph(
          state.p,
          state.h,
          getPhase_ph(p=state.p, h=state.h));
    ddph := if getPhase_ph(p=state.p, h=state.h) == 2 then state.d*(state.d*
      derivs.cv/derivs.dpT + 1)/(derivs.dpT*state.T) else (state.d*(derivs.cv
      *state.d + derivs.pt))/(state.d*state.d*derivs.pd*derivs.cv + state.T*
      derivs.pt^2);

    annotation (Documentation(info="<html>
<p>This function calculates the density derivative w.r.t. absolute pressure at constant specific enthalpy of R134a (e.g., use setState_phX function for input). The derivative is modelled by the fundamental equation of state of Tillner-Roth and Baehr (1994). It can be used for manual state transformations (e.g. from density to pressure).
</p>
</html>"));
  end density_derp_h;

  redeclare function extends isentropicEnthalpy
    "Isentropic enthalpy of downstream pressure and upstream thermodynamic state (specific entropy)"
  algorithm
    h_is := hofps(p_downstream, specificEntropy(refState));
    annotation (Inline=true, Documentation(info="<html>
<p>
This function calculates the specific enthalpy of R134a for an isentropic pressure change
from refState.p to p_downstream (e.g., use setState_phX function for input of refState).
</p>

<p>
The function can be used for instance to calculate an isentropic efficiency
of a compressor or calculate the power consumption (obtained from the isentropic enthalpy)
for a given efficiency.
</p>

<p>
Example:
</p>
<blockquote><pre>
Medium.AbsolutePressure p_downstream=10e5;
Medium.SpecificEnthalpy h_downstream=4.1e5;
Medium.AbsolutePressure p_upstream=3e5;
Medium.SpecificEnthalpy h_upstream=4.0e5;

// Isentropic efficiency of a compressor:
Real eta_is;

equation

h_is = isentropicEnthalpy(p_downstream, Medium.setState_phX(p_upstream, h_upstream));

eta_is = (h_is-h_upstream)/(h_downstream - h_upstream);
</pre></blockquote>

</html>"));
  end isentropicEnthalpy;

  function derivsOf_ph
    "Derivatives required for inversion of temperature and density functions"

    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Integer phase "Number of phases";
    output Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs
      "Inverse derivatives for density and temperature";

  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    SaturationProperties sat "Saturation temperature and pressure";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties liq "Properties on liquid phase boundary";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties vap "Properties on vapor phase boundary";
    Modelica.Media.Common.NewtonDerivatives_ph newder "Newton derivatives";
    Real x "Vapor quality";
    Real dxv "1/(v_vap - v_liq)";
  algorithm
    derivs.p := p;
    derivs.h := h;
    derivs.phase := getPhase_ph(p, h);

    sat.psat := p;
    sat.Tsat := saturationTemperature(p);

    (derivs.rho,derivs.T) := dt_ph(p=p, h=h);

    if derivs.phase == 2 then
      liq := R134a_liqofdT(T=derivs.T);
      vap := R134a_vapofdT(T=derivs.T);
      x := if liq.h <> vap.h then (h - liq.h)/(vap.h - liq.h) else if h >=
        vap.h then 1 else 0;
      derivs.cv := Modelica.Media.R134a.Common.cv2Phase(
            liq=liq,
            vap=vap,
            x=x,
            p=p,
            T=derivs.T);
      dxv := if (liq.d <> vap.d) then liq.d*vap.d/(liq.d - vap.d) else 0.0;
      derivs.dpT := (vap.s - liq.s)*dxv;
    else
      f := f_R134a(d=derivs.rho, T=derivs.T);
      f.d := derivs.rho;
      f.T := derivs.T;
      f.R_s := Modelica.Media.R134a.R134aData.R_s;
      newder := Modelica.Media.Common.Helmholtz_ph(f=f);
      derivs.cv := -f.R_s*(f.tau*f.tau*f.ftautau);
      derivs.pd := newder.pd;
      derivs.pt := newder.pt;
      //derivs.dpT := 0;
    end if;

    annotation (Documentation(info="<html>
<p>This function calculates the derivatives required for an inversion of temperature and density function.
</p>
</html>"));
  end derivsOf_ph;

  function dt_ph
    "Density and temperature w.r.t. pressure and specific enthalpy"

    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    output Density d "Density";
    output Temperature T "Temperature";
  protected
    SaturationProperties sat(psat=p, Tsat=0)
      "Saturation temperature and pressure";
    SI.Pressure delp=1.0e-2 "Relative error in p in iteration";
    SI.SpecificEnthalpy delh=1.0e-2
      "Relative error in h in iteration";
    SI.SpecificEnthalpy hvapor=dewEnthalpy(sat=sat)
      "Vapor enthalpy";
    SI.SpecificEnthalpy hliquid=bubbleEnthalpy(sat=sat)
      "Liquid enthalpy";
    Integer error "Iteration error";
    Real x "Vapor quality";
    Real vvap "Specific volume vapor";
    Real vliq "Specific volume liquid";
  algorithm
    if ((h < hliquid) or (h > hvapor) or (p > Modelica.Media.R134a.R134aData.data.FPCRIT)) then
      (d,T,error) := TRANSFORM.Media.Fluids.R134a.R134a_ph.dtofphOnePhase(
            p,
            h,
            delp,
            delh);
    else
      vvap := 1/dewDensity(sat=sat);
      vliq := 1/bubbleDensity(sat=sat);
      x := (h - hliquid)/(hvapor - hliquid);
      error := 0;
      T := saturationTemperature(p);
      d := 1/(vliq + x*(vvap - vliq));
    end if;

    annotation (Documentation(info="<html>
<p>This function calculates the density and temperature of R134a from absolute pressure and specific enthalpy. In one-phase region the function calls the fundamental Helmholtz equation of Tillner-Roth (1994). In two-phase the density and temperature is computed from cubic splines for saturated pressure, liquid and vapor density.
</p>
<h4>Restrictions</h4>
The function cannot be inverted in a numerical way. Please use functions <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.rho_props_ph\">rho_props_ph</a> and <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.T_props_ph\">T_props_ph</a> for this purpose.
</html>"));
  end dt_ph;

  function dtofphOnePhase
    "Density and temperature w.r.t. pressure and specific enthalpy in one-phase region"

    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Enthalpy";
    input AbsolutePressure delp "Absolute error in p in iteration";
    input SpecificEnthalpy delh "Absolute error in h in iteration";

    output Density d "Density";
    output Temperature T "Temperature";
    output Integer error "1 if did not converged";

  protected
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    constant Real hl_coef[:, 4]=Modelica.Media.R134a.R134aData.hlcoef
      "Coefficients of cubic spline for h_liq(p)";
    constant Real dl_coef[:, 4]=Modelica.Media.R134a.R134aData.dlcoef
      "Coefficients of cubic spline for rho_liq(p)";
    constant Real T_coef[:, 4]=Modelica.Media.R134a.R134aData.Tcoef
      "Coefficients of cubic spline for Tsat(p)";
    constant Real dv_coef[:, 4]=Modelica.Media.R134a.R134aData.dvcoef
      "Coefficients of cubic spline for rho_vap(p)";

    SI.SpecificEnthalpy hl "Liquid enthalpy";
    Boolean liquid "Is liquid";
    Boolean supercritical "Is supercritical";
    Integer int "Interval number";
    Real pred "Reduced pressure";
    Real localx "Abscissa of local spline";
    Integer i "Newton iteration number";
    Real dh "Difference in h";
    Real dp "Difference in p";
    Real damping "Damping constant";
    Real det "Determinant";
    Real deld "Density change";
    Real delt "Temperature change";
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    Modelica.Media.Common.NewtonDerivatives_ph nDerivs "Newton derivatives";
    Boolean found "Iteration converged";
  algorithm
    i := 0;
    error := 0;
    found := false;
    damping := 1.0;
    //by default no damping
    pred := p/Modelica.Media.R134a.R134aData.data.FPCRIT;
    (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
    localx := pred - p_breaks[int];
    // set decent initial guesses for d and T
    supercritical := p > Modelica.Media.R134a.R134aData.data.FPCRIT;
    if supercritical then
      // iteration seems to work better if coming from high densities
      d := Modelica.Media.R134a.R134aData.data.FDCRIT*3.0;
      //      dTR.T := data.TCRIT + 10.0;
      // linear approximation that can be made generic
      T := 270.0 + 120.0*(h/Modelica.Media.R134a.R134aData.data.HCRIT);
    else
      liquid := h < 1.01*Modelica.Media.R134a.R134aData.data.HCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx,
        hl_coef[int, 1:4]);
      if liquid then
        damping := 0.3;
        //damping on the liquid side
        d := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dl_coef[int,1:4])*1.5;
        T := Modelica.Media.R134a.Common.CubicSplineEval(localx, T_coef[int, 1:4]);
      else
        d := Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dv_coef[int,1:4])*0.95;
        T := Modelica.Media.R134a.Common.CubicSplineEval(localx, T_coef[int, 1:4]);
      end if;
    end if;

    // the Newton iteration
    while ((i < 50) and not found) loop
      f := f_R134a(d, T);
      // nDerivs are the symbolic derivatives needed in the iteration
      // for given d and T
      nDerivs := Modelica.Media.Common.Helmholtz_ph(f);
      dh := nDerivs.h - h;
      dp := nDerivs.p - p;
      if ((abs(dh) <= delh) and (abs(dp) <= delp)) then
        found := true;
        error := if not found then 1 else 0;
      end if;
      det := nDerivs.ht*nDerivs.pd - nDerivs.pt*nDerivs.hd;
      if abs(det) < 1e-10 then
        det := sign(det)*1e-10;
      end if;
      delt := (nDerivs.pd*dh - nDerivs.hd*dp)/det;
      deld := (nDerivs.ht*dp - nDerivs.pt*dh)/det;
      T := T - damping*delt;
      d := d - damping*deld;
      // Check for limit of state variables
      if T < Modelica.Media.R134a.R134aData.triple.TTRIPLE then
        T := Modelica.Media.R134a.R134aData.triple.TTRIPLE + 0.1;
      end if;
      if d <= 0.0 then
        d := Modelica.Media.R134a.R134aData.triple.DVTRIPLE;
      elseif d > 1.5*Modelica.Media.R134a.R134aData.triple.DLTRIPLE then
        d := Modelica.Media.R134a.R134aData.triple.DLTRIPLE;
      end if;
      i := i + 1;
    end while;

    annotation (Documentation(info="<html>
<p>This function calculates the density and temperature of R134a from absolute pressure and specific enthalpy in one-phase region. The function calls the fundamental Helmholtz equation of Tillner-Roth (1994) which is requiring density and temperature for input. Thus, a newton iteration is performed to determine density and temperature. The newton iteration stops if the inputs for pressure difference delp and specific enthalpy difference delh are larger than the actual differences derived from the newton iteration.
</p>
<h4>Restrictions</h4>
The function shall only be used for one-phase inputs since the fundamental equation is not valid for two-phase states.
</html>"));
  end dtofphOnePhase;

  function dtofpsOnePhase
    "Inverse iteration in one phase region (d,T) = f(p,s)"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input AbsolutePressure delp "Absolute iteration accuracy";
    input SpecificEntropy dels "Absolute iteration accuracy";
    output Density d "Density";
    output Temperature T "Temperature";
    output Integer error "Error flag: trouble if different from 0";

  protected
    constant SI.SpecificHeatCapacity cp_start=1300
      "Heat capacity for the first estimate of the enthalpy";
    constant SI.SpecificEntropy ds_start=5
      "Difference in s from which the Newton iteration in d and T takes over";
    SaturationProperties sat(psat=p, Tsat=0) "Saturation pressure";
    SpecificEnthalpy h "Specific enthalpy";
    SpecificEntropy s0 "Entropy of the start point";
    Temperature T0 "Temperature of the start point";
    Integer i "Iteration number";
    Real ds "Difference in s";
    Real dp "Difference in p";
    Real det "Determinant";
    Modelica.Media.Common.HelmholtzDerivs f
      "Dimensionless Helmholtz function and derivatives w.r.t. dimensionless d and T";
    Modelica.Media.Common.NewtonDerivatives_ps nDerivs "Newton derivatives";
    Boolean found "Iteration converged";
  algorithm
    error := 0;
    // start: heating or cooling at constant pressure from saturation or from the critical point
    if p > Modelica.Media.R134a.R134aData.data.FPCRIT then
      h := Modelica.Media.R134a.R134aData.data.HCRIT;
      s0 := Modelica.Media.R134a.R134aData.data.SCRIT;
      T0 := Modelica.Media.R134a.R134aData.data.FTCRIT;
    else
      T0 := saturationTemperature(p);
      s0 := bubbleEntropy(sat);
      h := bubbleEnthalpy(sat);
      if s > s0 then
        s0 := dewEntropy(sat);
        h := dewEnthalpy(sat);
      end if;
    end if;
    h := h + cp_start*T0*(exp((s - s0)/cp_start) - 1);

    // approach through the enthalpy, whose derivative w.r.t. s at constant p is T
    i := 0;
    found := false;
    while ((i < 20) and not found) loop
      (d,T) := dtofphOnePhase(p, h, 1e-2, 1e-2);
      f := f_R134a(d=d, T=T);
      nDerivs := Modelica.Media.Common.Helmholtz_ps(f);
      ds := nDerivs.s - s;
      found := abs(ds) <= ds_start;
      h := h - T*ds;
      i := i + 1;
    end while;

    // Newton iteration in d and T
    i := 0;
    found := false;
    while ((i < 50) and not found) loop
      f := f_R134a(d=d, T=T);
      nDerivs := Modelica.Media.Common.Helmholtz_ps(f);
      ds := nDerivs.s - s;
      dp := nDerivs.p - p;
      found := abs(ds) <= dels and abs(dp) <= delp;
      det := nDerivs.st*nDerivs.pd - nDerivs.pt*nDerivs.sd;
      T := T - (nDerivs.pd*ds - nDerivs.sd*dp)/det;
      d := d - (nDerivs.st*dp - nDerivs.pt*ds)/det;
      i := i + 1;
    end while;
    if not found then
      error := 1;
    end if;

    annotation (Documentation(info="<html>
<p>This function calculates the density and temperature of R134a from absolute pressure and specific entropy in one-phase region. The function calls the fundamental helmholtz equation of Tillner-Roth (1994) which is requiring density and temperature for input. Thus, a newton iteration is performed to determine density and temperature. The newton iteration stops if the inputs for pressure difference delp and specific entropy difference dels are larger than the actual differences derived from the newton iteration.
</p>
<h4>Restrictions</h4>
The function shall only be used for one-phase inputs since the fundamental equation is not valid for two-phase states.
</html>"));
  end dtofpsOnePhase;

  function f_R134a
    "Calculation of helmholtz derivatives by density and temperature"
    extends Modelica.Icons.Function;

    input Density d "Density";
    input Temperature T "Temperature";
    output Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  protected
    Real delta "Reduced density";
    Real tau "Reduced temperature";
    Modelica.Media.Common.HelmholtzDerivs fid "Helmholtz derivstives";

  algorithm
    delta := d/Modelica.Media.R134a.R134aData.data.DCRIT;
    tau := Modelica.Media.R134a.R134aData.data.TCRIT/T;
    fid := fid_R134a(delta=delta, tau=tau);
    f := fres_R134a(delta=delta, tau=tau);
    f.f := f.f + fid.f;
    f.fdelta := f.fdelta + fid.fdelta;
    f.fdeltadelta := f.fdeltadelta + fid.fdeltadelta;
    f.ftau := f.ftau + fid.ftau;
    f.ftautau := f.ftautau + fid.ftautau;
    f.d := d;
    f.T := T;
    f.R_s := Modelica.Media.R134a.R134aData.R_s;

    annotation (Documentation(info="<html>
This function adds the ideal gas contribution of the fundamental equation to the residual contribution and computes the helmholtz derivatives w.r.t. temperature and density.
</html>"));
  end f_R134a;

  function fid_R134a "Helmholtz coefficients of ideal part"
    extends Modelica.Icons.Function;

    input Real delta "Reduced density (delta=d/dcrit)";
    input Real tau "Reduced temperature (tau=Tcrit/T)";
    output Modelica.Media.Common.HelmholtzDerivs fid
      "Helmholtz derivatives of ideal part";
  protected
    Modelica.Media.R134a.R134aData.Ideal id "Ideal coefficients";
    Real atau=abs(tau) "|tau|";
    Real adelta=abs(delta) "|delta|";
  algorithm
    fid.delta := delta;
    fid.tau := tau;
    fid.f := Modelica.Math.log(adelta) + id.a[1] + id.a[2]*atau + id.a[3]*
      Modelica.Math.log(atau) + id.a[4]*atau^(-0.5) + id.a[5]*atau^(-0.75);
    fid.fdelta := 1.0/adelta;
    fid.fdeltadelta := -1.0/(adelta*adelta);
    fid.ftau := id.a[2] + id.a[3]/atau - 0.5*id.a[4]*atau^(-1.5) - 0.75*id.a[
      5]*atau^(-1.75);
    fid.ftautau := -id.a[3]/(atau*atau) + 0.75*id.a[4]*atau^(-2.5) + 1.3125*
      id.a[5]*atau^(-2.75);
    fid.fdeltatau := 0.0;
    fid.d := fid.delta*Modelica.Media.R134a.R134aData.data.DCRIT;
    fid.T := Modelica.Media.R134a.R134aData.data.TCRIT/fid.tau;
    fid.R_s := Modelica.Media.R134a.R134aData.R_s;

    annotation (Documentation(info="<html>
This function computes the ideal gas helmholtz derivatives of the fundamental equation of Tillner-Roth and Baehr for R134a (1994) w.r.t. to reduced temperature (tau=T_crit/T) and reduced density (delta=rho/rho_crit).
</html>"));
  end fid_R134a;

  function fres_R134a "Calculation of helmholtz derivatives"
    extends Modelica.Icons.Function;

    input Real delta "Reduced density (delta=d/dcrit)";
    input Real tau "Reduced temperature (tau=Tcrit/T)";
    output Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  protected
    Modelica.Media.R134a.R134aData.Residual res "Residual coefficient";
    Real k "Helping var";
    Real dc "Helping var";
    Real cdc "Helping var";
  algorithm
    f.tau := abs(tau);
    f.delta := abs(delta);
    f.f := 0.0;
    f.ftau := 0.0;
    f.fdelta := 0.0;
    f.ftautau := 0.0;
    f.fdeltadelta := 0.0;
    f.fdeltatau := 0.0;
    for i in 1:res.ns1 loop
      k := res.n[i]*f.delta^res.d[i]*f.tau^res.t[i];
      f.f := f.f + k;
      f.fdelta := f.fdelta + k*res.d[i];
      f.fdeltadelta := f.fdeltadelta + k*res.d[i]*(res.d[i] - 1.0);
      f.ftau := f.ftau + k*res.t[i];
      f.ftautau := f.ftautau + k*res.t[i]*(res.t[i] - 1.0);
      f.fdeltatau := f.fdeltatau + k*res.t[i]*res.d[i];
    end for;
    for i in res.ns1 + 1:21 loop
      dc := f.delta^res.c[i];
      cdc := res.c[i]*dc;
      k := Modelica.Math.exp(-dc)*res.n[i]*delta^res.d[i]*f.tau^res.t[i];
      f.f := f.f + k;
      f.fdelta := f.fdelta + k*(res.d[i] - cdc);
      f.fdeltadelta := f.fdeltadelta + k*((res.d[i] - cdc)*(res.d[i] - 1.0 -
        cdc) - res.c[i]*cdc);
      f.ftau := f.ftau + k*res.t[i];
      f.ftautau := f.ftautau + k*res.t[i]*(res.t[i] - 1.0);
      f.fdeltatau := f.fdeltatau + k*res.t[i]*(res.d[i] - cdc);
    end for;
    f.fdelta := f.fdelta/delta;
    f.fdeltadelta := f.fdeltadelta/(delta*delta);
    f.ftau := f.ftau/tau;
    f.ftautau := f.ftautau/(tau*tau);
    f.fdeltatau := f.fdeltatau/(delta*tau);
    f.d := f.delta*Modelica.Media.R134a.R134aData.data.DCRIT;
    f.T := Modelica.Media.R134a.R134aData.data.TCRIT/f.tau;
    f.R_s := Modelica.Media.R134a.R134aData.R_s;

    annotation (Documentation(info="<html>
This function computes the residual helmholtz derivatives of the fundamental equation of Tillner-Roth and Baehr for R134a (1994) w.r.t. to reduced temperature (tau=T_crit/T) and reduced density (delta=rho/rho_crit). The function can be used for special properties depending just on the residual derivative parts.
</html>"));
  end fres_R134a;

  function getPhase_ph "Number of phases by pressure and specific enthalpy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";

    output Integer phase "Number of phases";

  protected
    SaturationProperties sat(psat=p, Tsat=0)
      "Saturation temperature and pressure";
    SI.SpecificEnthalpy hl=bubbleEnthalpy(sat)
      "Liquid enthalpy";
    SI.SpecificEnthalpy hv=dewEnthalpy(sat) "Vapor enthalpy";

  algorithm
    phase := if ((h <= hl) or (h >= hv) or (p > Modelica.Media.R134a.R134aData.data.FPCRIT)) then 1
       else 2;

    annotation (Inline=false, Documentation(info="<html>
This function computes the number of phases for R134a depending on the inputs for absolute pressure and specific enthalpy. It makes use of cubic spline functions for liquid and vapor specific enthalpy.
</html>"));
  end getPhase_ph;

  function getPhase_ps "Number of phases by pressure and entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    output Integer phase "Number of phases";

  protected
    SaturationProperties sat(psat=p, Tsat=0)
      "Saturation temperature and pressure";
    SI.SpecificEntropy sl=bubbleEntropy(sat) "Liquid entropy";
    SI.SpecificEntropy sv=dewEntropy(sat) "Vapor entropy";

  algorithm
    phase := if ((s < sl) or (s > sv) or (p > Modelica.Media.R134a.R134aData.data.FPCRIT)) then 1
       else 2;

    annotation (Documentation(info="<html>
This function computes the number of phases for R134a depending on the inputs for absolute pressure and specific entropy. It makes use of cubic spline functions for liquid and vapor specific entropy.
</html>"));
  end getPhase_ps;

  function sofph "Specific entropy from pressure and specific enthalpy, with the density and temperature of the same state"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Density d "Density at p and h";
    input Temperature T "Temperature at p and h";
    output SpecificEntropy s "Specific entropy";

  protected
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties liq "Properties on liquid phase boundary";
    SaturationProperties sat "Saturation temperature and pressure";
    Modelica.Media.R134a.Common.PhaseBoundaryProperties vap "Properties on vapor phase boundary";

    SI.MassFraction x "Vapor quality";

  algorithm
    if TRANSFORM.Media.Fluids.R134a.R134a_ph.getPhase_ph(p, h) == 2 then
      sat.psat := p;
      sat.Tsat := TRANSFORM.Media.Fluids.R134a.R134a_ph.saturationTemperature(p);
      liq := TRANSFORM.Media.Fluids.R134a.R134a_ph.R134a_liqofdT(T=T);
      vap := TRANSFORM.Media.Fluids.R134a.R134a_ph.R134a_vapofdT(T=T);
      x := if liq.h <> vap.h then (h - liq.h)/(vap.h - liq.h) else if
        h >= vap.h then 1 else 0;
      s := liq.s + x*(vap.s - liq.s);
    else
      f := TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(d, T);
      s := Modelica.Media.R134a.R134aData.R_s*(f.tau*f.ftau - f.f);
    end if;

    annotation (
      Inline=false,
      derivative(noDerivative=d, noDerivative=T) = sofph_der,
      Documentation(info="<html>
<p>This function calculates the specific entropy of R134a. Density and temperature are inputs so that they are not calculated again.</p>
</html>"));
  end sofph;

  function sofph_der "Time derivative of sofph"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Density d "Density at p and h";
    input Temperature T "Temperature at p and h";
    input Real p_der "Time derivative of the pressure";
    input Real h_der "Time derivative of the specific enthalpy";
    output Real s_der "Time derivative of the specific entropy";
  algorithm
    s_der := (h_der - p_der/d)/T;
    annotation (Inline=false, Documentation(info="<html>
<p>From T ds = dh - dp/d, which holds for liquid, vapor and their mixture.</p>
</html>"));
  end sofph_der;

  function hofps "Specific enthalpy from pressure and specific entropy"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    output SpecificEnthalpy h "Specific enthalpy";

  protected
    Density d "Density";
    Temperature T "Temperature";
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm
    if TRANSFORM.Media.Fluids.R134a.R134a_ph.getPhase_ps(p, s) == 1 then
      (d,T) := TRANSFORM.Media.Fluids.R134a.R134a_ph.dtofpsOnePhase(
            p=p,
            s=s,
            delp=1e-2,
            dels=1e-5);
      f := TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(d=d, T=T);
      h := Modelica.Media.R134a.R134aData.R_s*T*(f.tau*f.ftau + f.delta*f.fdelta);
    else
      h := TRANSFORM.Media.Fluids.R134a.R134a_ph.hofpsTwoPhase(p, s);
    end if;
    annotation (
      Inline=false,
      derivative=hofps_der,
      Documentation(info="<html>
<p>This function calculates the specific enthalpy of R134a from absolute pressure and specific entropy, for example behind an ideal compressor.</p>
</html>"));
  end hofps;

  function hofps_der "Time derivative of hofps"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    input Real p_der "Time derivative of the pressure";
    input Real s_der "Time derivative of the specific entropy";
    output Real h_der "Time derivative of the specific enthalpy";
  protected
    Density d "Density";
    Temperature T "Temperature";
  algorithm
    (d,T) := TRANSFORM.Media.Fluids.R134a.R134a_ph.dt_ph(p, TRANSFORM.Media.Fluids.R134a.R134a_ph.hofps(p, s));
    h_der := T*s_der + p_der/d;
    annotation (Inline=false, Documentation(info="<html>
<p>From dh = T ds + dp/d, which holds for liquid, vapor and their mixture.</p>
</html>"));
  end hofps_der;

  function hofpsTwoPhase
    "Isentropic specific enthalpy in two phase region h(p,s)"
    extends Modelica.Icons.Function;
    input AbsolutePressure p "Pressure";
    input SpecificEntropy s "Specific entropy";
    output SpecificEnthalpy h "Specific enthalpy";

  protected
    SaturationProperties sat "Saturation temperature and pressure";
    SI.MassFraction x "Vapor quality";
    SI.SpecificEntropy sl "Liquid entropy";
    SI.SpecificEntropy sv "Vapor entropy";
    SI.SpecificEnthalpy hl "Liquid enthalpy";
    SI.SpecificEnthalpy hv "Vapor enthalpy";
  algorithm
    sat.psat := p;
    // dummy
    sat.Tsat := 0;
    hl := bubbleEnthalpy(sat=sat);
    hv := dewEnthalpy(sat=sat);
    sl := bubbleEntropy(sat=sat);
    sv := dewEntropy(sat=sat);
    x := (s - sl)/(sv - sl);
    h := hl + x*(hv - hl);

    annotation (Documentation(info="<html>
This function computes the specific enthalpy in two-phase for R134a depending on the inputs for absolute pressure and specific entropy. It makes use of cubic spline functions for liquid and vapor specific enthalpy as well as specific entropy.
</html>"));
  end hofpsTwoPhase;

  function R134a_liqofdT "Properties on liquid boundary phase"

    extends Modelica.Icons.Function;

    input Temperature T "Temperature";

    output Modelica.Media.R134a.Common.PhaseBoundaryProperties liq
      "Properties on liquid boundary phase";
  protected
    SI.Temperature T_liq "Liquid temperature";
    SI.Density d_liq "Liquid density";
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm
    if T < Modelica.Media.R134a.R134aData.data.FTCRIT then
      d_liq := bubbleDensity(setSat_T(T));
      T_liq := T;
    else
      d_liq := Modelica.Media.R134a.R134aData.data.FDCRIT;
      T_liq := Modelica.Media.R134a.R134aData.data.FTCRIT;
    end if;
    f := f_R134a(d_liq, T_liq);
    liq := Modelica.Media.R134a.Common.helmholtzToBoundaryProps(f);

  end R134a_liqofdT;

  function R134a_vapofdT "Properties on vapor boundary phase"

    extends Modelica.Icons.Function;

    input Temperature T "Temperature";

    output Modelica.Media.R134a.Common.PhaseBoundaryProperties vap
      "Properties on vapor boundary phase";
  protected
    SI.Temperature T_vap "Vapor temperature";
    SI.Density d_vap "Vapor density";
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
  algorithm
    if T < Modelica.Media.R134a.R134aData.data.FTCRIT then
      d_vap := dewDensity(setSat_T(T));
      T_vap := T;
    else
      d_vap := Modelica.Media.R134a.R134aData.data.FDCRIT;
      T_vap := Modelica.Media.R134a.R134aData.data.FTCRIT;
    end if;
    f := f_R134a(d_vap, T_vap);
    vap := Modelica.Media.R134a.Common.helmholtzToBoundaryProps(f);

  end R134a_vapofdT;

  function rho_ph_der "Time derivative function of density_ph"
    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs "Record for derivatives";
    input Real p_der "Derivative of pressure";
    input Real h_der "Derivative of specific enthalpy";
    output Real d_der "Derivative of density";
  algorithm
    if (derivs.phase == 2) then
      d_der := (derivs.rho*(derivs.rho*derivs.cv/derivs.dpT + 1.0)/(derivs.dpT
        *derivs.T))*p_der + (-derivs.rho*derivs.rho/(derivs.dpT*derivs.T))*
        h_der;
    else
      d_der := ((derivs.rho*(derivs.cv*derivs.rho + derivs.pt))/(derivs.rho*
        derivs.rho*derivs.pd*derivs.cv + derivs.T*derivs.pt*derivs.pt))*p_der
         + (-derivs.rho*derivs.rho*derivs.pt/(derivs.rho*derivs.rho*derivs.pd
        *derivs.cv + derivs.T*derivs.pt*derivs.pt))*h_der;
    end if;

    annotation (Documentation(info="<html>
This function calculates the derivative of density w.r.t. time. It is used as derivative function for <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.rho_props_ph\"> rho_props_ph</a>.
</html>"));
  end rho_ph_der;

  function rho_props_ph
    "Density as function of pressure and specific enthalpy"
    extends Modelica.Icons.Function;

    input SI.Pressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    input Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs
      "Record for the calculation of rho_ph_der";
    output SI.Density d "Density";
  algorithm
    d := derivs.rho;

    annotation (
      derivative(noDerivative=derivs) = rho_ph_der,
      Inline=false,
      LateInline=true,
      Documentation(info="<html>
This function integrates the derivative of density w.r.t. time in order to allow a numerical inversion for the complex fundamental equation of state.
</html>"));
  end rho_props_ph;

  function T_ph_der "Time derivative function of T_ph"
    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs "Auxiliary record";
    input Real p_der "Derivative of pressure";
    input Real h_der "Derivative of specific enthalpy";
    output Real T_der "Derivative of temperature";
  algorithm
    if (derivs.phase == 2) then
      T_der := 1/derivs.dpT*p_der;
    else
      T_der := ((-derivs.rho*derivs.pd + derivs.T*derivs.pt)/(derivs.rho*
        derivs.rho*derivs.pd*derivs.cv + derivs.T*derivs.pt*derivs.pt))*p_der
         + ((derivs.rho*derivs.rho*derivs.pd)/(derivs.rho*derivs.rho*derivs.pd
        *derivs.cv + derivs.T*derivs.pt*derivs.pt))*h_der;
    end if;

    annotation (Documentation(info="<html>
This function calculates the derivative of temperature w.r.t. time. It is used as derivative function for <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.T_props_ph\"> T_props_ph</a>.
</html>"));
  end T_ph_der;

  function T_props_ph
    "Temperature as function of pressure and specific enthalpy"
    extends Modelica.Icons.Function;

    input AbsolutePressure p "Pressure";
    input SpecificEnthalpy h "Specific enthalpy";
    input Modelica.Media.R134a.Common.InverseDerivatives_rhoT derivs
      "Record for the calculation of T_ph_der";
    output Temperature T "Temperature";
  algorithm
    T := derivs.T;

    annotation (
      derivative(noDerivative=derivs) = T_ph_der,
      Inline=false,
      LateInline=true,
      Documentation(info="<html>
This function integrates the derivative of temperature w.r.t. time in order to allow a numerical inversion for the complex fundamental equation of state.
</html>"));
  end T_props_ph;

  redeclare function extends setSmoothState
    "Smooth transition function between state_a and state_b"
    import Modelica.Media.Common.smoothStep;
  algorithm
    state := ThermodynamicState(
      p=smoothStep(
        x,
        state_a.p,
        state_b.p,
        x_small),
      h=smoothStep(
        x,
        state_a.h,
        state_b.h,
        x_small),
      T=temperature_ph(smoothStep(
        x,
        state_a.p,
        state_b.p,
        x_small), smoothStep(
        x,
        state_a.h,
        state_b.h,
        x_small)),
      d=density_ph(smoothStep(
        x,
        state_a.p,
        state_b.p,
        x_small), smoothStep(
        x,
        state_a.h,
        state_b.h,
        x_small)),
      phase=0);
    annotation (Inline=true);
  end setSmoothState;

  function dofpT "Compute d for given p and T"
    extends Modelica.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Temperature";
    input SI.Pressure delp "Iteration converged if (p-pre(p) < delp)";
    output SI.Density d "Density";

  protected
    constant Real p_breaks[:]=Modelica.Media.R134a.R134aData.pbreaks
      "Grid points of reduced pressure";
    constant Real dl_coef[:, 4]=Modelica.Media.R134a.R134aData.dlcoef
      "Coefficients of cubic spline for rho_liq(p)";
    constant Real dv_coef[:, 4]=Modelica.Media.R134a.R134aData.dvcoef
      "Coefficients of cubic spline for rho_vap(p)";
    constant Real T_breaks[:]=Modelica.Media.R134a.R134aData.Tbreaks
      "Grid points of reduced temperature";
    constant Real dlt_coef[:, 4]=Modelica.Media.R134a.R134aData.dltcoef
      "Coefficients of cubic spline for rho_liq(T)";
    constant Real dvt_coef[:, 4]=Modelica.Media.R134a.R134aData.dvtcoef
      "Coefficients of cubic spline for rho_vap(T)";

    Boolean liquid "Is liquid";
    Boolean supercritical "Is supercritical (p > pcrit)";
    Boolean highT "= true for high temperature";
    Integer int "Interval number";
    Real pred "Reduced pressure";
    Real Tred "Reduced temperature";
    Real localx "Abscissa of local spline";
    Integer i "Newton iteration number";
    Real dp "Pressure difference";
    SI.Density deld "Density step";
    Modelica.Media.Common.HelmholtzDerivs f
      "Dimensionless Helmholtz function and derivatives w.r.t. delta and tau";
    Modelica.Media.Common.NewtonDerivatives_pT nDerivs
      "Derivatives needed in Newton iteration";
    Boolean found "Flag for iteration success";
    Integer error "1 if did not converged";

  algorithm
    i := 0;
    error := 0;
    found := false;
    pred := p/Modelica.Media.R134a.R134aData.data.FPCRIT;
    Tred := T/Modelica.Media.R134a.R134aData.data.FTCRIT;
    highT := (Tred > 0.95);
    // Guess values for density computed as function of p for high temperature, as function of T for low Temperature
    // this improves convergence properties (see discussion in #3695)
    if highT then
      (int,error) := Modelica.Media.R134a.Common.FindInterval(pred, p_breaks);
      localx := pred - p_breaks[int];
    else
      (int,error) := Modelica.Media.R134a.Common.FindInterval(Tred, T_breaks);
      localx := Tred - T_breaks[int];
    end if;
    // set decent initial guesses for d and T
    supercritical := p > Modelica.Media.R134a.R134aData.data.FPCRIT;
    if supercritical then
      // iteration seems to work better if coming from high densities
      d := Modelica.Media.R134a.R134aData.data.FDCRIT*3.0;
      liquid := true;
    else
      liquid := T <= TRANSFORM.Media.Fluids.R134a.R134a_ph.saturationTemperature(p);
      if liquid then
        d := if highT then Modelica.Media.R134a.R134aData.data.FDCRIT*max(1, Modelica.Media.R134a.Common.CubicSplineEval(localx, dl_coef[int,1:4]))*1.02
                      else Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dlt_coef[int,1:4])*1.02;
      else
        d := if highT then Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dv_coef[int,1:4])*0.95
                      else Modelica.Media.R134a.R134aData.data.FDCRIT*Modelica.Media.R134a.Common.CubicSplineEval(localx, dvt_coef[int,1:4])*0.95;
      end if;
    end if;

    // the pressure of a liquid rises ever faster with density: from a density above the one sought the iteration cannot
    // pass into the two-phase region, where the equation of state has further solutions
    if liquid then
      f := TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(d, T);
      nDerivs := Modelica.Media.Common.Helmholtz_pT(f);
      while (nDerivs.p < p or nDerivs.pd <= 0) and i < 100 loop
        i := i + 1;
        d := 1.05*d;
        f := TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(d, T);
        nDerivs := Modelica.Media.Common.Helmholtz_pT(f);
      end while;
      i := 0;
    end if;

    while ((i < 100) and not found) loop
      f := TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(d, T);
      nDerivs := Modelica.Media.Common.Helmholtz_pT(f);
      dp := nDerivs.p - p;
      if (abs(dp) <= delp) then
        found := true;
      end if;
      deld := dp/nDerivs.pd;
      d := d - deld;
      i := i + 1;
    end while;

    annotation (derivative=dofpT_der, Documentation(info="<html>
<p>This function calculates the density of R134a from absolute pressure and temperature. The state is liquid up to the saturation temperature and at it, and vapor above it.
</p>
<h4>Restrictions</h4>
The function cannot be inverted in a numerical way. Please use functions <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.rho_props_ph\">rho_props_ph</a> and <a href=\"modelica://TRANSFORM.Media.Fluids.R134a.R134a_ph.T_props_ph\">T_props_ph</a> for this purpose.
</html>"));
  end dofpT;

  function dofpT_der "Time derivative of dofpT"
    extends Modelica.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Temperature";
    input SI.Pressure delp "Iteration converged if (p-pre(p) < delp)";
    input Real p_der "Time derivative of the pressure";
    input Real T_der "Time derivative of the temperature";
    input Real delp_der "Not used";
    output Real d_der "Time derivative of the density";
  protected
    Modelica.Media.Common.NewtonDerivatives_ph c "Partial derivatives with respect to density and temperature";
  algorithm
    c := Modelica.Media.Common.Helmholtz_ph(TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(TRANSFORM.Media.Fluids.R134a.R134a_ph.dofpT(p, T, delp), T));
    d_der := (p_der - c.pt*T_der)/c.pd;
    annotation (Documentation(info="<html>
<p>The jump at the saturation temperature has no derivative and is left out.</p>
</html>"));
  end dofpT_der;

  function hofpT "Compute h for given p and T"
    extends Modelica.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Temperature";
    input SI.Pressure delp
      "Iteration converged if (p-pre(p) < delp)";
    output SI.SpecificEnthalpy h "Specific Enthalpy";

  protected
    SI.Density d "Density";
    Modelica.Media.Common.HelmholtzDerivs f "Helmholtz derivatives";
    SaturationProperties sat "Saturation at the pressure";

  algorithm
    d := dofpT(p, T, delp);
    f := f_R134a(d, T);
    h := Modelica.Media.R134a.R134aData.data.R_s*T*(f.tau*f.ftau + f.delta*f.fdelta);
    // the tables of the saturation enthalpies differ from the equation of state in the last digits: without this limit
    // a state at the boiling point could count as two-phase
    if p < Modelica.Media.R134a.R134aData.data.FPCRIT then
      sat.psat := p;
      sat.Tsat := TRANSFORM.Media.Fluids.R134a.R134a_ph.saturationTemperature(p);
      h := if T <= sat.Tsat then min(h, TRANSFORM.Media.Fluids.R134a.R134a_ph.bubbleEnthalpy(sat) - 0.01) else max(h, TRANSFORM.Media.Fluids.R134a.R134a_ph.dewEnthalpy(sat) + 0.01);
    end if;

    annotation (derivative=hofpT_der, Documentation(info="<html>
<p>This function calculates the specific enthalpy of R134a from absolute pressure and temperature. The state is liquid up to the saturation temperature and at it, and vapor above it.
</p>
</html>"));
  end hofpT;

  function hofpT_der "Time derivative of hofpT"
    extends Modelica.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Temperature";
    input SI.Pressure delp "Iteration converged if (p-pre(p) < delp)";
    input Real p_der "Time derivative of the pressure";
    input Real T_der "Time derivative of the temperature";
    input Real delp_der "Not used";
    output Real h_der "Time derivative of the specific enthalpy";
  protected
    Modelica.Media.Common.NewtonDerivatives_ph c "Partial derivatives with respect to density and temperature";
  algorithm
    c := Modelica.Media.Common.Helmholtz_ph(TRANSFORM.Media.Fluids.R134a.R134a_ph.f_R134a(TRANSFORM.Media.Fluids.R134a.R134a_ph.dofpT(p, T, delp), T));
    h_der := c.hd*(p_der - c.pt*T_der)/c.pd + c.ht*T_der;
    annotation (Documentation(info="<html>
<p>The jump at the saturation temperature has no derivative and is left out.</p>
</html>"));
  end hofpT_der;

  annotation (Documentation(info="<html>
<p>
Calculation of fluid properties for Tetrafluoroethane (R134a) in the fluid region of 0.0039 bar (Triple pressure) to 700 bar and 169.85 Kelvin (Triple temperature) to 455 Kelvin.
</p>
<p>
The equations are those of <code>Modelica.Media.R134a.R134a_ph</code>, which stops the run for a pressure and a temperature within 1 K of saturation. Here such a state is liquid up to the saturation temperature and at it, and vapor above it. Use this medium where a temperature that is not that of the fluid, for example that of a wall, can pass the saturation temperature. The density from pressure and temperature is also right for liquid close to the critical pressure.
</p>
<h4>Restriction</h4>
<p>
The functions provided by this package shall be used inside of the restricted limits according to the referenced literature.
</p>
<ul>
 <li>
    <strong> 0.0039 bar &le; p &le; 700 bar </strong>
 </li>
 <li>
    <strong> 169.85 Kelvin &le; T &le; 455 Kelvin  </strong>
 </li>
 <li>
    <strong> explicit for pressure and specific enthalpy </strong>
 </li>
</ul>

<h4>Origin</h4>
<p>
Changed copy of <code>Modelica.Media.R134a.R134a_ph</code> of the Modelica Standard Library 4.1.0, whose data tables it uses. The original is under the 3-Clause BSD License, Copyright &copy; 1998-2025, Modelica Association and contributors. The text of the license is at the top of the source code of this package.
</p>

<p><strong>References</strong></p>
<dl><dt>Baehr, H.D. and Tillner-Roth, R.: </dt>
<dd><strong>Thermodynamic Properties of Environmentally Acceptable Refrigerants -
Equations of State and Tables for Ammonia, R22, R134a, R152a, and R123</strong>. Springer-Verlag, Berlin (Germany), 1994.</dd>
</dl>
<dl><dt>Klein, McLinden and Laesecke: </dt>
<dd><strong>An improved extended corresponding states method for estimation of viscosity of pure refrigerants and mixtures</strong>.
Int. J. Refrig., Vol. 20, No.3, pp. 208-217, 1997.</dd>
</dl>
<dl><dt>McLinden, Klein. and Perkins: </dt>
<dd><strong>An extended corresponding states model for the thermal conductivity
of refrigerants and refrigerant mixtures</strong>.
Int. J. Refrig., 23 (2000) 43-63.</dd>
</dl>
<dl><dt>Okada and Higashi: </dt>
<dd><strong>Surface tension correlation of HFC-134a and HCFC-123</strong>.
Proceedings of the Joint Meeting of IIR Commissions B1, B2, E1, and E2, Padua, Italy, pp. 541-548, 1994.</dd>
</dl>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/R134a/R134a_ph.html\">Refrigerant R134a</a> (web page).</p>
</html>"));
end R134a_ph;
