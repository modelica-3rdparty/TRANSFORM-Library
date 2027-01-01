within TRANSFORM.Nuclear.ReactorKinetics.Reactivity;
model FissionProducts "Fission product balance and reactivity model"
  import Modelica.Fluid.Types.Dynamics;
  // Fission products
  replaceable record Data =
      TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_0
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct
    "Fission product data" annotation (choicesAllMatching=true);
  Data data "Fission product data";
  final parameter Integer nC=data.nC "# of fission products";
  final parameter Integer nFS=data.nFS "# of fissile sources";
  final parameter Integer nT=data.nT
    "# of fission types (e.g., thermal/fast)";
  final parameter Real[nC,nC] parents=data.parents
    "# of atoms of the row substance per decay of the column one";
  parameter Integer nC_add=0
    "# of additional substances (i.e., trace fluid substances)";
  parameter SItf.NonDim fissionSources_start[nFS]=fill(1/nFS, nFS)
    "Fraction of fissions in each fissile source, sum = 1"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  parameter SItf.NonDim fissionTypes_start[nFS,nT]=fill(
      1/nT,
      nFS,
      nT)
    "Fraction of each fission type per source, sum(row) = 1"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  parameter SItf.NonDim nu_bar_start=2.4 "Neutrons per fission"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  parameter SI.Energy w_f_start=200e6*1.6022e-19 "Energy released per fission"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  parameter SI.MacroscopicCrossSection SigmaF_start=1
    "Macroscopic fission cross-section of fissile material"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  parameter SI.Area sigmasA_start[nC]=data.sigmasA
    "Microscopic absorption cross-section"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  parameter Real fissionYields_start[nC,nFS,nT]=data.fissionYields
    "# of product atoms per fission, by source and type"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  parameter SItf.InverseTime lambdas_start[nC]=data.lambdas
    "Decay constants for each fission product"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  input SItf.NonDim dfissionSources[nFS]=fill(0, nFS)
    "Change in fraction of fissions in each fissile source"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SItf.NonDim dfissionTypes[nFS,nT]=fill(
      0,
      nFS,
      nT)
    "Change in fraction of each fission type per source"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SItf.NonDim dnu_bar=0 "Change in neutrons per fission" annotation (
      Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SI.Energy dw_f=0 "Change in energy released per fission" annotation (
      Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SI.MacroscopicCrossSection dSigmaF=0
    "Change in macroscopic fission cross-section of fissile material"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SI.Area dsigmasA[nC]=fill(0, nC)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Products"));
  input Real dfissionYields[nC,nFS,nT]=fill(
      0,
      nC,
      nFS,
      nT)
    "Change in # of product atoms per fission, by source and type"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Products"));
  input SItf.InverseTime dlambdas[nC]=fill(0, nC)
    "Change in decay constants for each fission product" annotation (Dialog(tab=
         "Parameter Change", group="Inputs: Fission Products"));
  SItf.NonDim fissionSources[nFS]=fissionSources_start + dfissionSources
    "Fraction of fissions in each fissile source, sum = 1";
  SItf.NonDim fissionTypes[nFS,nT]=fissionTypes_start + dfissionTypes
    "Fraction of each fission type per source, sum(row) = 1";
  SItf.NonDim nu_bar=nu_bar_start + dnu_bar "Neutrons per fission";
  SI.Energy w_f=w_f_start + dw_f "Energy released per fission";
  SI.MacroscopicCrossSection SigmaF=SigmaF_start + dSigmaF
    "Macroscopic fission cross-section of fissile material";
  SI.Area sigmasA[nC]=sigmasA_start + dsigmasA
    "Microscopic absorption cross-section";
  Real fissionYields[nC,nFS,nT]=fissionYields_start + dfissionYields
    "# of product atoms per fission, by source and type";
  SItf.InverseTime lambdas[nC]=lambdas_start + dlambdas
    "Decay constants for each fission product";
  parameter SI.Power Q_fission_start=1e6
    "Initial fission power, without decay heat"
    annotation (Dialog(tab="Initialization"));
  input SI.Power Q_fission=Q_fission_start
    "Fission power, without decay heat"
    annotation (Dialog(group="Inputs"));
  input SI.Volume V=V_start "Fuel volume that holds the fission products"
    annotation (Dialog(group="Inputs"));
  parameter SI.Volume V_start=0.1
    "Fuel volume that holds the fission products"
    annotation (Dialog(tab="Initialization"));
  parameter Boolean use_history=false
    "= true to start after a power history, false at equilibrium"
    annotation (Dialog(tab="Initialization"));
  parameter Real[:,2] history=fill(0, 0, 2)
    "History of the fission power up to the start of the run, beginning with fresh fuel, rows of {time in s, power in W}"
    annotation (Dialog(tab="Initialization", enable=use_history));
  // A steady start begins at equilibrium, so the start values must belong to it
  final parameter Boolean startFromHistory=use_history and (traceDynamics == Dynamics.FixedInitial or traceDynamics == Dynamics.DynamicFreeInitial)
    "= true if the history sets the start values";
  parameter SItf.ExtraPropertyExtrinsic mCs_start[nC]=
      Functions.Initial_FissionProducts(
      nC,
      nFS,
      nT,
      parents,
      fissionSources_start,
      fissionTypes_start,
      w_f_start,
      SigmaF_start,
      sigmasA_start,
      fissionYields_start,
      lambdas_start,
      fill(1e10, nC),
      Q_fission_start,
      V_start,
      startFromHistory,
      history) "Initial # of atoms of each fission product in the fuel volume"
    annotation (Dialog(tab="Initialization"));
  parameter Dynamics traceDynamics=Dynamics.DynamicFreeInitial
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Real mC_nominal[nC]=fill(1e-6, nC)
    "Nominal # of fission product atoms, for scaling only"
    annotation (Dialog(tab="Advanced"));
  SItf.NeutronFlux phi "Neutron flux";
  SItf.ExtraPropertyFlowRate mC_gens[nC]
    "Net generation rate of each fission product";
  SItf.ExtraPropertyExtrinsic mCs[nC](each stateSelect=StateSelect.prefer,
      start=mCs_start) "# of atoms of each fission product in the fuel volume";
  // Either mCs or mCs_scaled can become the state, so both have the start value
  SItf.ExtraPropertyExtrinsic mCs_scaled[nC](start=mCs_start ./ mC_nominal)
    "mCs scaled by mC_nominal";
  input SItf.ExtraPropertyExtrinsic mCs_add[nC_add]=fill(0, nC_add)
    "# of atoms of each additional substance" annotation (Dialog(group="Inputs: Additional Reactivity"));
  input SI.Volume Vs_add=0.1 "Deprecated: not used, removed in 2.0.0"
    annotation (Dialog(tab="Advanced", group="Deprecated"));
  parameter SI.Area sigmasA_add_start[nC_add]=fill(0, nC_add)
    "Microscopic absorption cross-section"
    annotation (Dialog(group="Additional Reactivity", tab="Initialization"));
  input SI.Area dsigmasA_add[nC_add]=fill(0, nC_add)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(group="Inputs: Additional Reactivity", tab="Parameter Change"));
  SI.Area sigmasA_add[nC_add]=sigmasA_add_start + dsigmasA_add
    "Microscopic absorption cross-section";
  parameter SItf.NonDim rhos_start[nC]={-sigmasA_start[j]*mCs_start[j]/(
      nu_bar_start*SigmaF_start)/V_start for j in 1:nC}
    "Initial reactivity of each fission product"
    annotation (Dialog(tab="Outputs", enable=false));
  output SItf.NonDim rhos[nC] "Reactivity of each fission product"
    annotation (Dialog(tab="Outputs", enable=false));
  output SItf.ExtraPropertyFlowRate[nC_add] mC_gens_add
    "Generation rate of the additional substances, negative"
    annotation (Dialog(
      group="Additional Reactivity",
      tab="Outputs",
      enable=false));
  output SItf.NonDim rhos_add[nC_add]
    "Reactivity of each additional substance" annotation (Dialog(
      group="Additional Reactivity",
      tab="Outputs",
      enable=false));
initial equation
  // 1e20 1/(m2.s) is above the flux of any reactor in steady operation
  assert(max(cat(1, {0}, sigmasA_start, sigmasA_add_start)) <= 0 or noEvent(phi < 1e20),
    "The neutron flux at the start is " + String(phi) + " 1/(m2.s), more than any reactor has in steady operation. It is the fission power over w_f*SigmaF*V: check SigmaF_start and V, whose defaults are for no particular reactor.",
    AssertionLevel.warning);
  if traceDynamics == Dynamics.FixedInitial then
    mCs = mCs_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(mCs) = zeros(nC);
  end if;
equation
  assert(nC == 0 or startFromHistory or not use_history,
    "The power history does not set the fission products, because their balances start steady. To use it, set their dynamics to FixedInitial: fissionProductDynamics in the kinetics and core models, traceDynamics in FissionProducts.",
    AssertionLevel.warning);
  assert(nC == 0 or noEvent(abs(sum(fissionSources) - 1) < 1e-3),
    "The shares in fissionSources_start + dfissionSources add up to " + String(sum(fissionSources)) + ", not to 1: the amounts of the fission products are wrong by this factor.",
    AssertionLevel.warning);
  for k in 1:nFS loop
    assert(nC == 0 or noEvent(abs(fissionSources[k]) <= 0 or abs(sum(fissionTypes[k, :]) - 1) < 1e-3),
      "The shares in row " + String(k) + " of fissionTypes_start + dfissionTypes add up to " + String(sum(fissionTypes[k, :])) + ", not to 1: the amounts of the fission products are wrong.",
      AssertionLevel.warning);
  end for;
  if traceDynamics == Dynamics.SteadyState then
    zeros(nC) = mC_gens[:];
    mCs[:] = mCs_scaled[:] .* mC_nominal;
  else
    der(mCs_scaled[:]) = mC_gens[:] ./ mC_nominal;
    mCs[:] = mCs_scaled[:] .* mC_nominal;
  end if;
  phi =Q_fission/(w_f*SigmaF)/V;
  for j in 1:nC loop
    mC_gens[j] =Q_fission/w_f*sum({fissionSources[k]*sum({fissionTypes[k, m]*
      fissionYields[j, k, m] for m in 1:nT}) for k in 1:nFS}) - lambdas[j]*mCs[
      j] + sum(lambdas .* mCs[:] .* parents[j, :]) - sigmasA[j]*mCs[j]*
      Q_fission/(w_f*SigmaF)/V;
    rhos[j] =-sigmasA[j]*mCs[j]/(nu_bar*SigmaF)/V;
  end for;
  // Additional substances from another source, at the neutron flux of the fuel: SigmaF belongs to the volume V
  for j in 1:nC_add loop
    mC_gens_add[j] =-sigmasA_add[j]*mCs_add[j]*Q_fission/(w_f*SigmaF)/V;
    rhos_add[j] = -sigmasA_add[j]*mCs_add[j]/(nu_bar*SigmaF)/V;
  end for;
  annotation (defaultComponentName="fissionProducts", Icon(coordinateSystem(
          preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/BatemanEquations.jpg")}),
    Documentation(info="<html>
<p>Balance and reactivity of fission products that stay in the fuel, all in one volume <code>V</code> at one neutron flux. When fluid volumes hold the products, use <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts_externalBalance_withTritium\">FissionProducts_externalBalance_withTritium</a>; for substances that only absorb neutrons, such as boron, use <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Reactivity.TraceSubstances\">TraceSubstances</a>.</p>
<h4>Equations</h4>
<p>The reactivity of a product is <code>-sigmasA*mCs/(nu_bar*SigmaF*V)</code>: its absorption relative to the neutrons from fission, for small amounts of absorber.</p>
<p>The model gives the additional substances, such as boron in the coolant beside the fuel, the neutron flux of the fuel. Their reactivity is <code>-sigmasA_add*mCs_add/(nu_bar*SigmaF*V)</code>, with the same fuel volume <code>V</code>: it depends on the number of atoms, not on the volume that holds them.</p>
<h4>Use</h4>
<p>Give <code>V_start</code> and <code>SigmaF_start</code> of the fuel and <code>Q_fission_start</code>, the power at the start; the defaults belong to no reactor. The shares <code>fissionSources_start</code> and each row of <code>fissionTypes_start</code> must add up to 1; a warning says when they do not.</p>
<p>By default the products start at equilibrium, which stable ones reach only after centuries. For fuel whose past is known, set <code>use_history = true</code>, give the fission power in <code>history</code> and set <code>traceDynamics = FixedInitial</code>.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/Reactivity/FissionProducts.html\">Fission products and xenon</a> (web page).</p>
</html>"));
end FissionProducts;
