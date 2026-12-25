within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Distributed;
partial model PartialIsotopesExternal "Base class for isotope models with external balances"

  parameter Integer nV=1 "# of discrete volumes"
annotation (Dialog(tab="Internal Interface", group="Inputs"));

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
  input SItf.NonDim SF_Q_fission[nV]=fill(1/nV, nV)
    "Fraction of Q_fission in each volume, sum = 1"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SItf.ExtraPropertyExtrinsic[nV,nC] mCs(start=mCs_start)={{0 for j in 1:nC} for i in 1:nV}
    "# of atoms of each isotope in each volume"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  parameter SItf.ExtraPropertyExtrinsic[nV,nC] mCs_start=fill(0,nV,nC)
    "Initial # of atoms of each isotope in each volume"
    annotation (Dialog(tab="Initialization"));

  Real phis_Q[nV](each unit="1/(m2.J)") "Neutron flux in each volume per unit of Q_fission";
  SItf.NeutronFlux phi[nV] "Neutron flux";
  SItf.ExtraPropertyFlowRate mC_gens[nV,nC]
    "Net generation rate of each isotope";
  SItf.NonDim rhos[nV,nC] "Reactivity of each isotope";

  SI.Power Qs_near[nV] = zeros(nV)
    "Near-field decay power in each volume";
  SI.Power Qs_far[nV] = zeros(nV)
    "Far-field decay power in each volume";

equation
  for i in 1:nV loop
    phis_Q[i] = SF_Q_fission[i]/TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Functions.fissileAmount(sum(data.w_f[k]*data.sigmasF[k]*mCs[i,
      data.actinideIndex[k]] for k in 1:data.nA)+sum(data.w_c[k]*data.sigmasA[k]*mCs[i,k] for k in 1:data.nC));
    phi[i] = Q_fission*phis_Q[i];
  end for;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-100,-100},{100,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/BatemanEquations.jpg")}), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialIsotopesExternal;
