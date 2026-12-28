within TRANSFORM.Fluid.Volumes.BaseClasses;
partial model PartialTwoVolume_wlevel "Base model of a liquid and a vapor region with a level"
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true);
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics substanceDynamics=massDynamics
    "Formulation of substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter SI.Height level_start=0 "Start liquid level" annotation(Dialog(tab="Initialization"));
  parameter Medium.AbsolutePressure p_liquid_start=Medium.p_default "Pressure" annotation (
     Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Medium.AbsolutePressure p_vapor_start=Medium.p_default "Pressure" annotation (
     Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "= true to start from T_start, false from h_start"
    annotation (Evaluate=true, Dialog(tab="Initialization", group=
          "Start Value: Temperature"));
  parameter Medium.Temperature T_liquid_start=Medium.T_default "Temperature" annotation (
      Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter Medium.Temperature T_vapor_start=Medium.T_default "Temperature" annotation (
      Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter Medium.SpecificEnthalpy h_liquid_start=Medium.specificEnthalpy_pTX(
      p_liquid_start,
      T_liquid_start,
      X_liquid_start) "Specific enthalpy" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter Medium.SpecificEnthalpy h_vapor_start=Medium.specificEnthalpy_pTX(
      p_vapor_start,
      T_vapor_start,
      X_vapor_start) "Specific enthalpy" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter SI.MassFraction X_liquid_start[Medium.nX]=Medium.X_default "Mass fraction"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SI.MassFraction X_vapor_start[Medium.nX]=Medium.X_default "Mass fraction"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SItf.ExtraProperty C_liquid_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
  parameter SItf.ExtraProperty C_vapor_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
//   Medium.BaseProperties medium_liquid(
//     each preferredMediumStates=true,
//     p(start=p_liquid_start),
//     h(start=h_liquid_start),
//     T(start=Medium.temperature_phX(
//           p_liquid_start,
//           h_liquid_start,
//           X_liquid_start[1:Medium.nXi])),
//     Xi(start=X_liquid_start[1:Medium.nXi]));
//
//   Medium.BaseProperties medium_vapor(
//     each preferredMediumStates=true,
//     p(start=p_vapor_start),
//     h(start=h_vapor_start),
//     T(start=Medium.temperature_phX(
//           p_vapor_start,
//           h_vapor_start,
//           X_vapor_start[1:Medium.nXi])),
//     Xi(start=X_vapor_start[1:Medium.nXi]));
  Medium.BaseProperties medium_liquid(
    preferredMediumStates=not (energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState
         and (traceDynamics == Dynamics.SteadyState or Medium.nC == 0)),
    p(start=p_liquid_start),
    h(start=if not use_T_start then h_liquid_start else Medium.specificEnthalpy_pTX(
          p_liquid_start,
          T_liquid_start,
          X_liquid_start[1:Medium.nXi])),
    T(start=if use_T_start then T_liquid_start else Medium.temperature_phX(
          p_liquid_start,
          h_liquid_start,
          X_liquid_start[1:Medium.nXi])),
    Xi(start=X_liquid_start[1:Medium.nXi]),
    X(start=X_liquid_start),
    d(start=if use_T_start then Medium.density_pTX(
          p_liquid_start,
          T_liquid_start,
          X_liquid_start[1:Medium.nXi]) else Medium.density_phX(
          p_liquid_start,
          h_liquid_start,
          X_liquid_start[1:Medium.nXi]))) "Fluid properties in the liquid region";
  Medium.BaseProperties medium_vapor(
    preferredMediumStates=not (energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState
         and (traceDynamics == Dynamics.SteadyState or Medium.nC == 0)),
    p(start=p_vapor_start),
    h(start=if not use_T_start then h_vapor_start else Medium.specificEnthalpy_pTX(
          p_vapor_start,
          T_vapor_start,
          X_vapor_start[1:Medium.nXi])),
    T(start=if use_T_start then T_vapor_start else Medium.temperature_phX(
          p_vapor_start,
          h_vapor_start,
          X_vapor_start[1:Medium.nXi])),
    Xi(start=X_vapor_start[1:Medium.nXi]),
    X(start=X_vapor_start),
    d(start=if use_T_start then Medium.density_pTX(
          p_vapor_start,
          T_vapor_start,
          X_vapor_start[1:Medium.nXi]) else Medium.density_phX(
          p_vapor_start,
          h_vapor_start,
          X_vapor_start[1:Medium.nXi]))) "Fluid properties in the vapor region";
  // Inputs provided to the volume model
  input SI.Height level(start=level_start) = 0 "Liquid level" annotation(Dialog(group="Inputs"));
  input SI.Volume V_vapor(min=0) "Vapor volume" annotation(Dialog(group="Inputs"));
  // V_liquid or level is input but not both
  SI.Volume V_liquid(min=0) "Liquid volume";
  // Total quantities
  SI.Mass m_liquid "Liquid region mass";
  SI.InternalEnergy U_liquid "Liquid region internal energy";
  SI.Mass mXi_liquid[Medium.nXi] "Species mass";
  SItf.ExtraPropertyExtrinsic mC_liquid[Medium.nC] "Trace substance extrinsic value";
  SI.Mass[Medium.nC] mC_scaled_liquid(start=m_liquid_start*C_liquid_start ./ Medium.C_nominal) "Trace substance extrinsic value over Medium.C_nominal";
  SI.Mass m_vapor "Vapor region mass";
  SI.InternalEnergy U_vapor "Vapor region internal energy";
  SI.Mass mXi_vapor[Medium.nXi] "Species mass";
  SItf.ExtraPropertyExtrinsic mC_vapor[Medium.nC] "Trace substance extrinsic value";
  SItf.ExtraPropertyExtrinsic[Medium.nC] mC_scaled_vapor(start=m_vapor_start*C_vapor_start ./ Medium.C_nominal) "Trace substance extrinsic value over Medium.C_nominal";
  // C has the additional parameter because it is not included in the medium
  // i.e.,Xi has medium[:].Xi but there is no variable medium[:].C
  SItf.ExtraProperty C_liquid[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_liquid_start)
    "Trace substance mass-specific value";
  SItf.ExtraProperty C_vapor[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_vapor_start)
    "Trace substance mass-specific value";
  // Mass Balance
  SI.MassFlowRate mb_liquid "Net mass flow rate into the liquid region";
  SI.MassFlowRate mb_vapor "Net mass flow rate into the vapor region";
  // Energy Balance
  SI.HeatFlowRate Ub_liquid
    "Net energy flow rate into the liquid region";
  SI.HeatFlowRate Ub_vapor
    "Net energy flow rate into the vapor region";
  // Species Balance
  SI.MassFlowRate mXib_liquid[Medium.nXi]
    "Net species mass flow rates into the liquid region";
  SI.MassFlowRate mXib_vapor[Medium.nXi]
    "Net species mass flow rates into the vapor region";
  // Trace Balance
  SItf.ExtraPropertyFlowRate mCb_liquid[Medium.nC]
    "Net trace substance flow rates into the liquid region";
  SItf.ExtraPropertyFlowRate mCb_vapor[Medium.nC]
    "Net trace substance flow rates into the vapor region";
protected
  parameter Boolean initialize_p=not Medium.singleState
    "= true to set up initial equations for pressure";
  final parameter SI.Mass m_liquid_start(fixed=false)
    "Liquid mass at the start if mC_scaled_liquid can become the state, else 0";
  final parameter SI.Mass m_vapor_start(fixed=false)
    "Vapor mass at the start if mC_scaled_vapor can become the state, else 0";
initial equation
  // Mass Balance
  if massDynamics == Dynamics.FixedInitial then
    if initialize_p then
      medium_liquid.p = p_liquid_start;
      medium_vapor.p = p_vapor_start;
    end if;
    level = level_start;
  elseif massDynamics == Dynamics.SteadyStateInitial then
    if initialize_p then
      der(medium_liquid.p) = 0;
      der(medium_vapor.p) = 0;
    end if;
    der(level) = 0;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.FixedInitial then
    /*
    if use_T_start then
      medium.T = T_start;
    else
      medium.h = h_start;
    end if;
    */
    if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates
         == IndependentVariables.phX then
      medium_liquid.h = h_liquid_start;
      medium_vapor.h = h_vapor_start;
    elseif use_T_start then
      medium_liquid.T = T_liquid_start;
      medium_vapor.T = T_vapor_start;
    else
      medium_liquid.h = h_liquid_start;
      medium_vapor.h = h_vapor_start;
    end if;
  elseif energyDynamics == Dynamics.SteadyStateInitial then
    /*
    if use_T_start then
      der(medium.T) = 0;
    else
      der(medium.h) = 0;
    end if;
    */
    if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates
         == IndependentVariables.phX then
      der(medium_liquid.h) = 0;
      der(medium_vapor.h) = 0;
    else
      der(medium_liquid.T) = 0;
      der(medium_vapor.T) = 0;
    end if;
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.FixedInitial then
    medium_liquid.Xi = X_liquid_start[1:Medium.nXi];
    medium_vapor.Xi = X_vapor_start[1:Medium.nXi];
  elseif substanceDynamics == Dynamics.SteadyStateInitial then
    der(medium_liquid.Xi) = zeros(Medium.nXi);
    der(medium_vapor.Xi) = zeros(Medium.nXi);
  end if;
  // Trace Balance
  if traceDynamics == Dynamics.FixedInitial then
    C_liquid = C_liquid_start;
    C_vapor = C_vapor_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(mC_liquid) = zeros(Medium.nC);
    der(mC_vapor) = zeros(Medium.nC);
  end if;
  m_liquid_start = if (massDynamics == Dynamics.SteadyState and traceDynamics == Dynamics.DynamicFreeInitial) or (massDynamics <> Dynamics.SteadyState and traceDynamics == Dynamics.SteadyState) then m_liquid else 0;
  m_vapor_start = if (massDynamics == Dynamics.SteadyState and traceDynamics == Dynamics.DynamicFreeInitial) or (massDynamics <> Dynamics.SteadyState and traceDynamics == Dynamics.SteadyState) then m_vapor else 0;
equation
  assert(not (energyDynamics <> Dynamics.SteadyState and massDynamics ==
    Dynamics.SteadyState) or Medium.singleState,
    "Bad combination of dynamics options and Medium not conserving mass if fluidVolumes are fixed.");
  // Total Quantities
  m_liquid = V_liquid*medium_liquid.d;
  U_liquid = m_liquid*medium_liquid.u;
  mXi_liquid = m_liquid*medium_liquid.Xi;
  mC_liquid = m_liquid*C_liquid;
  m_vapor = V_vapor*medium_vapor.d;
  U_vapor = m_vapor*medium_vapor.u;
  mXi_vapor = m_vapor*medium_vapor.Xi;
  mC_vapor = m_vapor*C_vapor;
  // Mass Balance
  if massDynamics == Dynamics.SteadyState then
    0 = mb_liquid;
    0 = mb_vapor;
  else
    der(m_liquid) = mb_liquid;
    der(m_vapor) = mb_vapor;
  end if;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    0 = Ub_liquid;
    0 = Ub_vapor;
  else
    // Also with a steady energy balance: see PartialVolume
    der(U_liquid) = Ub_liquid;
    der(U_vapor) = Ub_vapor;
  end if;
  // Species Balance. Steady only with a steady mass: see PartialVolume
  if substanceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    zeros(Medium.nXi) = mXib_liquid;
    zeros(Medium.nXi) = mXib_vapor;
  else
    der(mXi_liquid) = mXib_liquid;
    der(mXi_vapor) = mXib_vapor;
  end if;
  // Trace Balance. Steady only with a steady mass: see PartialVolume
  if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    zeros(Medium.nC) = mCb_liquid;
    zeros(Medium.nC) = mCb_vapor;
    mC_liquid = mC_scaled_liquid.*Medium.C_nominal;
    mC_vapor = mC_scaled_vapor.*Medium.C_nominal;
  elseif massDynamics == Dynamics.SteadyState then
    der(mC_scaled_liquid) = mCb_liquid./Medium.C_nominal;
    der(mC_scaled_vapor) = mCb_vapor./Medium.C_nominal;
    mC_liquid = mC_scaled_liquid.*Medium.C_nominal;
    mC_vapor = mC_scaled_vapor.*Medium.C_nominal;
  else
    // C_liquid and C_vapor are the states: see PartialVolume
    m_liquid*der(C_liquid) + C_liquid*der(m_liquid) = mCb_liquid;
    m_vapor*der(C_vapor) + C_vapor*der(m_vapor) = mCb_vapor;
    mC_liquid = mC_scaled_liquid.*Medium.C_nominal;
    mC_vapor = mC_scaled_vapor.*Medium.C_nominal;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialTwoVolume_wlevel;
