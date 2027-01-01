within TRANSFORM.Fluid.Machines.BaseClasses;
partial model PartialPumpVolume "Fluid held in a pump, or none (V = 0)"
  // The balances are those of Volumes.BaseClasses.PartialVolume. There V is an input, so a tool cannot see that it
  // is 0, and balances with derivatives of a stored amount that is always 0 do not start beside a volume or pipe.
  // Here V is a parameter, and with V = 0 the balances are steady. A change of the balances goes into both.
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  import Modelica.Fluid.Types.Dynamics;
  import Modelica.Media.Interfaces.Choices.IndependentVariables;
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium properties" annotation (choicesAllMatching=true);
  // Inputs provided to the volume model
  parameter SI.Volume V(min=0)=0 "Fluid volume; 0 for no storage"
    annotation (Evaluate=true, Dialog(group="Inputs"));
  // Initialization
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
  final parameter Dynamics substanceDynamics=massDynamics
    "Formulation of substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics", enable=V > 0));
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
    preferredMediumStates=not (energyBalance == Dynamics.SteadyState and massBalance == Dynamics.SteadyState
         and (traceBalance == Dynamics.SteadyState or Medium.nC == 0)),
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
  SItf.ExtraProperty C[Medium.nC](nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=if traceBalance == Dynamics.SteadyState and massBalance == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer, start=C_start)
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
  // The settings above count only with storage
  final parameter Dynamics energyBalance=if V > 0 then energyDynamics else Dynamics.SteadyState
    annotation (Evaluate=true);
  final parameter Dynamics massBalance=if V > 0 then massDynamics else Dynamics.SteadyState
    annotation (Evaluate=true);
  final parameter Dynamics substanceBalance=if V > 0 then substanceDynamics else Dynamics.SteadyState
    annotation (Evaluate=true);
  final parameter Dynamics traceBalance=if V > 0 then traceDynamics else Dynamics.SteadyState
    annotation (Evaluate=true);
  parameter Boolean initialize_p=not Medium.singleState
    "= true to set up initial equations for pressure";
  final parameter SI.Mass m_start(fixed=false)
    "Mass at the start if mC_scaled can become the state, else 0";
initial equation
  // Mass Balance
  if massBalance == Dynamics.FixedInitial then
    if initialize_p then
      medium.p = p_start;
    end if;
  elseif massBalance == Dynamics.SteadyStateInitial then
    if initialize_p then
      der(medium.p) = 0;
    end if;
  end if;
  // Energy Balance
  if energyBalance == Dynamics.FixedInitial then
    if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates
         == IndependentVariables.phX then
      medium.h = h_start;
    elseif use_T_start then
      medium.T = T_start;
    else
      medium.h = h_start;
    end if;
  elseif energyBalance == Dynamics.SteadyStateInitial then
    if Medium.ThermoStates == IndependentVariables.ph or Medium.ThermoStates
         == IndependentVariables.phX then
      der(medium.h) = 0;
    else
      der(medium.T) = 0;
    end if;
  end if;
  // Species Balance
  if substanceBalance == Dynamics.FixedInitial then
    medium.Xi = X_start[1:Medium.nXi];
  elseif substanceBalance == Dynamics.SteadyStateInitial then
    der(medium.Xi) = zeros(Medium.nXi);
  end if;
  // Trace Balance
  if traceBalance == Dynamics.FixedInitial then
    C = C_start;
  elseif traceBalance == Dynamics.SteadyStateInitial then
    der(mC) = zeros(Medium.nC);
  end if;
  m_start = if (massBalance == Dynamics.SteadyState and traceBalance == Dynamics.DynamicFreeInitial) or (massBalance <> Dynamics.SteadyState and traceBalance == Dynamics.SteadyState) then m else 0;
equation
  assert(not (energyBalance <> Dynamics.SteadyState and massBalance ==
    Dynamics.SteadyState) or Medium.singleState, "With massDynamics = SteadyState and a medium that is not singleState, energyDynamics must be SteadyState too.");
  assert(V >= 0, "Negative fluid volume V of the pump.");
  // Total Quantities
  m = V*medium.d;
  U = m*medium.u;
  mXi = m*medium.Xi;
  mC = m*C;
  // Mass Balance
  if massBalance == Dynamics.SteadyState then
    0 = mb;
  else
    der(m) = mb;
  end if;
  // Energy Balance
  if energyBalance == Dynamics.SteadyState and massBalance == Dynamics.SteadyState then
    0 = Ub;
  else
    // Also with a steady energy balance: a volume whose mass changes stores energy.
    der(U) = Ub;
  end if;
  // Species Balance
  if substanceBalance == Dynamics.SteadyState then
    zeros(Medium.nXi) = mXib;
  else
    der(mXi) = mXib;
  end if;
  // Trace Balance. mC_scaled has its equation in each branch: moved out of the if, it makes OpenModelica several
  // times slower with a steady mass balance. Like the energy, they are stored whenever the mass changes.
  if traceBalance == Dynamics.SteadyState and massBalance == Dynamics.SteadyState then
    zeros(Medium.nC) = mCb;
    mC = mC_scaled .* Medium.C_nominal;
  elseif massBalance == Dynamics.SteadyState then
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
<p>Base of <code>PartialPump</code>: one well-mixed fluid state in the volume <code>V</code>, with the balances of <a href=\"modelica://TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume\">PartialVolume</a> for a constant volume. An extending class sets the port equations and the net flow rates <code>mb</code>, <code>Ub</code>, <code>mXib</code> and <code>mCb</code>.</p>
<h4>Use</h4>
<ul>
<li>With <code>V = 0</code> nothing is stored and the balances are steady; <code>energyDynamics</code>, <code>massDynamics</code> and <code>traceDynamics</code> count only with <code>V</code> above 0.</li>
<li><code>V</code> is a parameter that is fixed when the model is translated.</li>
</ul>
</html>"));
end PartialPumpVolume;
