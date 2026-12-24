within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped;
partial model PartialIsotopes "Base class for isotope models with their own balances"
  import Modelica.Fluid.Types.Dynamics;

  replaceable record Data =
      TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_null
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.PartialIsotopes
    "Isotope data" annotation (choicesAllMatching=true);
  Data data "Isotope data";

  constant Integer nC=data.nC "# of isotopes";

  parameter SI.Power Q_fission_start=1e6
    "Initial fission power, without decay heat"
    annotation (Dialog(tab="Internal Interface", group="Initialization"));
  input SI.Power Q_fission=Q_fission_start
    "Fission power, without decay heat"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));

  parameter SItf.ExtraPropertyExtrinsic mCs_start[nC]=zeros(nC)
    "Initial # of atoms of each isotope" annotation (Dialog(tab="Initialization"));
  parameter Dynamics traceDynamics=Dynamics.DynamicFreeInitial
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));

  parameter Integer nC_ext=0
    "# of externally tracked substances (e.g., boron as a trace substance)"
    annotation (Dialog(group="Inputs: External Substances"));
  input SItf.ExtraPropertyExtrinsic mCs_ext[nC_ext]=fill(0, nC_ext)
    "# of atoms of each externally tracked substance"
    annotation (Dialog(group="Inputs: External Substances"));
  input SI.Area sigmasA_ext[nC_ext]=fill(0, nC_ext)
    "Microscopic absorption cross-section"
    annotation (Dialog(group="Inputs: External Substances"));

  SItf.NeutronFlux phi "Neutron flux";
  SItf.ExtraPropertyFlowRate mC_gens[nC]
    "Net generation rate of each isotope";
  SItf.ExtraPropertyExtrinsic mCs[nC](each stateSelect=StateSelect.prefer,
      start=mCs_start) "# of atoms of each isotope";
  SItf.NonDim rhos[nC] "Reactivity of each isotope";

  SItf.ExtraPropertyFlowRate[nC_ext] mC_gens_ext
    "Generation rate of the external substances, negative";
  SItf.NonDim rhos_ext[nC_ext] "Reactivity of each externally tracked substance";

  SI.Power Q_near=0 "Near-field decay power";
  SI.Power Q_far=0 "Far-field decay power";


  parameter SItf.NonDim rhos_start[nC]=zeros(nC)
    "Initial reactivity of each isotope"
    annotation (Dialog(tab="Internal Interface"), enable=false);

protected
  parameter Boolean isConstant[nC]=fill(false, nC)
    "= true for an isotope without balance, which starts at mCs_start with SteadyStateInitial too"
    annotation (Evaluate=true);
  SItf.ExtraPropertyExtrinsic mCs_scaled[nC]
    "mCs scaled by the C_nominal of the data";

initial equation
  if traceDynamics == Dynamics.FixedInitial then
    mCs = mCs_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    for j in 1:nC loop
      if isConstant[j] then
        mCs[j] = mCs_start[j];
      else
        der(mCs[j]) = 0;
      end if;
    end for;
  end if;
equation

  phi = Q_fission/(sum(data.w_f[k]*data.sigmasF[k]*mCs[data.actinideIndex[k]]
    for k in 1:data.nA)+sum(data.w_c[k]*data.sigmasA[k]*mCs[k] for k in 1:data.nC));

  // Mass Balance
  if traceDynamics == Dynamics.SteadyState then
    zeros(nC) = mC_gens[:];
    mCs[:] = mCs_scaled[:] .* data.C_nominal;
  else
    der(mCs_scaled[:]) = mC_gens[:] ./ data.C_nominal;
    mCs[:] = mCs_scaled[:] .* data.C_nominal;
  end if;

  // Externaly tracked substances
  for j in 1:nC_ext loop
    mC_gens_ext[j] = -sigmasA_ext[j]*mCs_ext[j]*phi;
    rhos_ext[j] = -sigmasA_ext[j]*mCs_ext[j]/sum(data.nus[1]*data.sigmasF[k]*mCs[
      data.actinideIndex[k]] for k in 1:data.nA);
  end for;

  annotation (
    defaultComponentName="reactivity",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{-100,
              -100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/BatemanEquations.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)));
end PartialIsotopes;
