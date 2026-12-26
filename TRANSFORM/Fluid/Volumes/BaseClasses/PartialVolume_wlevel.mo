within TRANSFORM.Fluid.Volumes.BaseClasses;
partial model PartialVolume_wlevel "Base fluid volume model with a liquid level"
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true);
  // Inputs provided to the volume model
  SI.Volume V(min=0) "Liquid volume";// annotation (Dialog(group="Inputs"));
  SI.Volume V_total=V "Volume of liquid and vapor, used with use_VaporMass";
  parameter Boolean use_VaporMass=false "= true to store the mass and energy of the vapor above the liquid"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  final parameter Dynamics substanceDynamics=massDynamics
    "Formulation of substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter SI.Height level_start=0.1 "Start liquid level" annotation(Dialog(tab="Initialization"));
  parameter Medium.AbsolutePressure p_start=Medium.p_default "Pressure" annotation (
     Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "= true to start from T_start, false from h_start"
    annotation (Evaluate=true, Dialog(tab="Initialization", group=
          "Start Value: Temperature"));
  parameter Medium.Temperature T_start=Medium.T_default "Temperature" annotation (
      Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter Medium.SpecificEnthalpy h_start=Medium.specificEnthalpy_pTX(
      p_start,
      T_start,
      X_start) "Specific enthalpy" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter SI.MassFraction X_start[Medium.nX]=Medium.X_default "Mass fraction"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SItf.ExtraProperty C_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
//   Medium.BaseProperties medium(
//     each preferredMediumStates=true,
//     p(start=p_start),
//     h(start=h_start),
//     T(start=Medium.temperature_phX(
//           p_start,
//           h_start,
//           X_start[1:Medium.nXi])),
//     Xi(start=X_start[1:Medium.nXi]));
  Medium.BaseProperties medium(
    preferredMediumStates=not use_VaporMass,
    p(start=p_start),
    // With the vapor, the enthalpy is that of the liquid and the vapor together, which the temperature does not tell
    h(start=if use_VaporMass or not use_T_start then h_start else Medium.specificEnthalpy_pTX(
          p_start,
          T_start,
          X_start[1:Medium.nXi])),
    T(start=if use_T_start and not use_VaporMass then T_start else Medium.temperature_phX(
          p_start,
          h_start,
          X_start[1:Medium.nXi])),
    Xi(start=X_start[1:Medium.nXi]),
    X(start=X_start),
    d(start=if use_T_start and not use_VaporMass then Medium.density_pTX(
          p_start,
          T_start,
          X_start[1:Medium.nXi]) else Medium.density_phX(
          p_start,
          h_start,
          X_start[1:Medium.nXi]))) "Fluid properties in the volume";
  // Total quantities
  input SI.Height level(start=level_start) "Liquid level" annotation(Dialog(group="Inputs"));
  // With the vapor, the mass and energy are the states: from pressure and enthalpy a tool finds them with the derivatives of the
  // density, which steam tables give less exactly for wet steam, and the balances drift.
  SI.Mass m(stateSelect=if use_VaporMass then StateSelect.prefer else StateSelect.default) "Mass";
  SI.InternalEnergy U(stateSelect=if use_VaporMass then StateSelect.prefer else StateSelect.default) "Internal energy";
  SI.Mass mXi[Medium.nXi] "Species mass";
  SItf.ExtraPropertyExtrinsic mC[Medium.nC] "Trace substance extrinsic value";
  SItf.ExtraPropertyExtrinsic[Medium.nC] mC_scaled(start=m_start*C_start ./ Medium.C_nominal) "Trace substance extrinsic value over Medium.C_nominal";
  // C has the additional parameter because it is not included in the medium
  // i.e.,Xi has medium[:].Xi but there is no variable medium[:].C
  SItf.ExtraProperty C[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_start)
    "Trace substance mass-specific value";
  // Mass Balance
  SI.MassFlowRate mb "Net mass flow rate into the volume";
  // Energy Balance
  SI.HeatFlowRate Ub
    "Net energy flow rate into the volume";
  // Species Balance
  SI.MassFlowRate mXib[Medium.nXi]
    "Net species mass flow rates into the volume";
  // Trace Balance
  SItf.ExtraPropertyFlowRate mCb[Medium.nC]
    "Net trace substance flow rates into the volume";
protected
  parameter Boolean initialize_p=not Medium.singleState
    "= true to set up initial equations for pressure";
  parameter Boolean saturatedLiquid=false
    "= true if the volume holds only saturated liquid, whose state follows from the pressure alone";
  final parameter SI.Mass m_start(fixed=false)
    "Mass at the start if mC_scaled can become the state, else 0";
initial equation
  // Mass Balance
  if massDynamics == Dynamics.FixedInitial then
    if initialize_p then
      medium.p = p_start;
    end if;
  elseif massDynamics == Dynamics.SteadyStateInitial then
    if saturatedLiquid then
      // Steady internal energy per mass, and so a steady pressure, from der(U) = Ub and der(m) = mb. Dymola does not find der(medium.p) here
      Ub = (medium.h - medium.p/medium.d)*mb;
    elseif initialize_p then
      der(medium.p) = 0;
    end if;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.FixedInitial then
    level = level_start;
  elseif energyDynamics == Dynamics.SteadyStateInitial then
    /*
    if use_T_start then
      der(medium.T) = 0;
    else
      der(medium.h) = 0;
    end if;
    */
    if saturatedLiquid and massDynamics <> Dynamics.DynamicFreeInitial then
      // A steady pressure is a steady enthalpy too, and nothing else would tell the amount of liquid
      level = level_start;
    elseif saturatedLiquid then
      Ub = (medium.h - medium.p/medium.d)*mb;
    elseif Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates
         == IndependentVariables.phX then
      der(medium.h) = 0;
    else
      der(medium.T) = 0;
    end if;
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.FixedInitial then
    medium.Xi = X_start[1:Medium.nXi];
  elseif substanceDynamics == Dynamics.SteadyStateInitial then
    der(medium.Xi) = zeros(Medium.nXi);
  end if;
  // Trace Balance
  if traceDynamics == Dynamics.FixedInitial then
    C = C_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(mC) = zeros(Medium.nC);
  end if;
  m_start = if (massDynamics == Dynamics.SteadyState and traceDynamics == Dynamics.DynamicFreeInitial) or (massDynamics <> Dynamics.SteadyState and traceDynamics == Dynamics.SteadyState) then m else 0;
equation
  assert(not (energyDynamics <> Dynamics.SteadyState and massDynamics ==
    Dynamics.SteadyState) or Medium.singleState,
    "Bad combination of dynamics options and Medium not conserving mass if fluidVolumes are fixed.");
  // Total Quantities
  m = (if use_VaporMass then V_total else V)*medium.d;
  U = m*medium.u;
  mXi = m*medium.Xi;
  mC = m*C;
  // Mass Balance
  if massDynamics == Dynamics.SteadyState then
    0 = mb;
  else
    der(m) = mb;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    0 = Ub;
  else
    // Also with a steady energy balance: see PartialVolume
    der(U) = Ub;
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.SteadyState then
    zeros(Medium.nXi) = mXib;
  else
    der(mXi) = mXib;
  end if;
  // Trace Balance. Steady only with a steady mass: see PartialVolume
  if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    zeros(Medium.nC) = mCb;
    mC = mC_scaled.*Medium.C_nominal;
  elseif massDynamics == Dynamics.SteadyState then
    der(mC_scaled) = mCb./Medium.C_nominal;
    mC = mC_scaled.*Medium.C_nominal;
  else
    // C is the state: see PartialVolume
    m*der(C) + C*der(m) = mCb;
    mC = mC_scaled.*Medium.C_nominal;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the volumes that have a liquid level and one fluid state, such as <code>Condenser</code> and <code>Deaerator</code>. <code>PartialTwoVolume_wlevel</code>, the base of <code>BoilerDrum</code>, gives the liquid and the vapor a state each.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>In <code>Condenser</code>, <code>Condenser2</code> and <code>Deaerator</code>, only the liquid is counted unless <code>use_VaporMass=true</code>: the vapor above it holds no mass or energy. Steady states are right, but with little liquid the pressure changes too fast.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>use_VaporMass=true</code> when the pressure during a transient matters. An extending class has to set <code>V_total</code>, the volume of liquid and vapor together; without it the switch has no effect.</li>
<li>The energy balance is steady only when both <code>energyDynamics</code> and <code>massDynamics</code> are <code>SteadyState</code>. A vessel whose mass can change stores energy also with <code>energyDynamics=SteadyState</code>, which then only leaves the start temperature free. The same holds for <code>traceDynamics</code> and the trace substances.</li>
<li><code>energyDynamics=FixedInitial</code> fixes the level at <code>level_start</code>, and <code>massDynamics=FixedInitial</code> the pressure at <code>p_start</code>. No option fixes a temperature: <code>T_start</code> and <code>h_start</code> are only guesses for the solver.</li>
<li><code>SteadyStateInitial</code> starts at the pressure and enthalpy that do not change with the flows and heat of the start. <code>Condenser</code>, <code>Condenser2</code> and <code>Deaerator</code> without the mass of the vapor hold only saturated liquid, so one of the two follows from the other; they start at <code>level_start</code> instead.</li>
<li>In <code>Condenser</code> and <code>Deaerator</code>, <code>level_start</code> counts from the bottom of the vessel, while <code>geometry.level_meas</code> counts from <code>geometry.level_0</code>.</li>
</ul>
</html>"));
end PartialVolume_wlevel;
