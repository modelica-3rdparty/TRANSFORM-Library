within TRANSFORM.Fluid.Volumes.BaseClasses;
partial model PartialVolume
    "Base fluid volume model"
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium properties" annotation (choicesAllMatching=true);
  // Inputs provided to the volume model
  input SI.Volume V(min=0) "Volume" annotation (Dialog(group="Inputs"));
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
  parameter SI.AbsolutePressure p_start=Medium.p_default "Pressure" annotation (
     Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "= true to start from T_start, false from h_start"
    annotation (Evaluate=true, Dialog(tab="Initialization", group=
          "Start Value: Temperature"));
  parameter SI.Temperature T_start=Medium.T_default "Temperature" annotation (
      Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter SI.SpecificEnthalpy h_start=Medium.specificEnthalpy_pTX(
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
  Medium.BaseProperties medium(
    preferredMediumStates=not (energyDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState
         and (traceDynamics == Dynamics.SteadyState or Medium.nC == 0)),
    p(start=p_start),
    h(start=if not use_T_start then h_start else Medium.specificEnthalpy_pTX(
          p_start,
          T_start,
          X_start[1:Medium.nXi])),
    T(start=if use_T_start then T_start else Medium.temperature_phX(
          p_start,
          h_start,
          X_start[1:Medium.nXi])),
    Xi(start=X_start[1:Medium.nXi]),
    X(start=X_start),
    d(start=if use_T_start then Medium.density_pTX(
          p_start,
          T_start,
          X_start[1:Medium.nXi]) else Medium.density_phX(
          p_start,
          h_start,
          X_start[1:Medium.nXi]))) "Fluid properties in the volume";
  // Total quantities
  SI.Mass m "Mass";
  SI.InternalEnergy U "Internal energy";
  SI.Mass mXi[Medium.nXi] "Species mass";
  SItf.ExtraPropertyExtrinsic mC[Medium.nC] "Trace substance extrinsic value";
  SItf.ExtraPropertyExtrinsic[Medium.nC] mC_scaled(start=m_start*C_start ./ Medium.C_nominal)
    "Trace substance extrinsic value over Medium.C_nominal";
  // C has the additional parameter because it is not included in the medium
  // i.e.,Xi has medium[:].Xi but there is no variable medium[:].C
  // The nominal value makes the solver accurate for small concentrations. It stops at 1: a larger one would
  // allow larger errors.
  SItf.ExtraProperty C[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_start)
    "Trace substance mass-specific value";
  // Mass Balance
  SI.MassFlowRate mb=0 "Net mass flow rate into the volume";
  // Energy Balance
  SI.HeatFlowRate Ub=0
    "Net energy flow rate into the volume";
  // Species Balance
  SI.MassFlowRate mXib[Medium.nXi]=zeros(Medium.nXi)
    "Net species mass flow rates into the volume";
  // Trace Balance
  SItf.ExtraPropertyFlowRate mCb[Medium.nC]=zeros(Medium.nC)
    "Net trace substance flow rates into the volume";

  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=medium.T);

protected
  parameter Boolean initialize_p=not Medium.singleState
    "= true to set up initial equations for pressure";
  final parameter SI.Mass m_start(fixed=false)
    "Mass at the start if mC_scaled can become the state, else 0";
initial equation
  // Mass Balance
  if massDynamics == Dynamics.FixedInitial then
    if initialize_p then
      medium.p = p_start;
    end if;
  elseif massDynamics == Dynamics.SteadyStateInitial then
    if initialize_p then
      der(medium.p) = 0;
    end if;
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
      medium.h = h_start;
    elseif use_T_start then
      medium.T = T_start;
    else
      medium.h = h_start;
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
    Dynamics.SteadyState) or Medium.singleState, "If 'massDynamics == Modelica.Fluid.Types.Dynamics.SteadyState', then it is
         required that 'energyDynamics==Modelica.Fluid.Types.Dynamics.SteadyState' or Medium not conserving mass if volume is fixed.");
  assert(V >= 0, "Negative volume: check the sizes given to the geometry of this volume.");
  // Machines.BaseClasses.PartialPumpVolume has the same balances: change both
  // Total Quantities
  m = V*medium.d;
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
    // Also with a steady energy balance: a volume whose mass changes stores energy.
    // Work of a volume that changes, d*(h - u)*der(V): p*der(V), but with singleState u does not follow p.
    der(U) = Ub - (if Medium.singleState then medium.d*(medium.h - medium.u) else medium.p)*der(V);
  end if;
  // Species Balance
  if substanceDynamics == Dynamics.SteadyState then
    zeros(Medium.nXi) = mXib;
  else
    der(mXi) = mXib;
  end if;
  // Trace Balance. mC_scaled has its equation in each branch: moved out of the if, it makes OpenModelica several
  // times slower with massDynamics = SteadyState. Like the energy, they are stored whenever the mass changes.
  if traceDynamics == Dynamics.SteadyState and massDynamics == Dynamics.SteadyState then
    zeros(Medium.nC) = mCb;
    mC = mC_scaled .* Medium.C_nominal;
  elseif massDynamics == Dynamics.SteadyState then
    // m still changes with the density, and tools cannot always differentiate it here
    der(mC_scaled) = mCb ./ Medium.C_nominal;
    mC = mC_scaled .* Medium.C_nominal;
  else
    // This is der(m*C) = mCb, written out so that C is the state. With der(mC), keeping C as the state gives
    // a nonlinear system in every volume, and with mC_scaled as the state C_start is lost when the initial
    // conditions are free (#94).
    m*der(C) + C*der(m) = mCb;
    mC = mC_scaled .* Medium.C_nominal;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the lumped fluid volumes: one well-mixed fluid state in the volume <code>V</code>, with storage of mass, energy, species and trace substances. An extending class sets <code>V</code>, the port equations and the net flow rates <code>mb</code>, <code>Ub</code>, <code>mXib</code> and <code>mCb</code>; one that it leaves out is zero.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A <code>V</code> that changes during a run exchanges the work <code>p*der(V)</code> with its surroundings. With a medium that has <code>singleState=true</code> it is <code>d*(h - u)*der(V)</code>, so that liquid which enters at the temperature of the volume does not change it.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The energy balance is steady only when both <code>energyDynamics</code> and <code>massDynamics</code> are <code>SteadyState</code>. A volume whose mass can change stores energy also with <code>energyDynamics=SteadyState</code>, which then only leaves the start temperature free. The same holds for <code>traceDynamics</code> and the trace substances.</li>
</ul>
</html>"));
end PartialVolume;
