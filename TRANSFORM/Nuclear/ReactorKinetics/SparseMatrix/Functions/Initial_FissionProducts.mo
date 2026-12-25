within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Functions;
function Initial_FissionProducts "Equilibrium isotope atoms, under construction"
extends TRANSFORM.Icons.UnderConstruction;
  extends TRANSFORM.Icons.Function;

  input Integer nC "# of isotopes";
  input SItf.NeutronFlux phi "Neutron flux";
  input SItf.InverseTime[nC] lambdas "Decay constants for each fission product";
  input Integer l_lambdas_col[:];
  input Integer l_lambdas_count[nC];
  input Real l_lambdas[size(l_lambdas_col, 1)]=fill(0, size(l_lambdas_col, 1))
    "need to correct uni - Matrix of parent sources (e.g., sum(column) = 0, 1, or 2)*lambdas for each fission product 'daughter'. Row is daughter, Column is parent.";

  input SI.Area sigmasA[nC]=fill(0, nC)
    "Microscopic absorption cross-section";
  input Integer f_sigmasA_col[:];
  input Integer f_sigmasA_count[nC];
  input Real f_sigmasA[size(f_sigmasA_col, 1)]=fill(0, size(f_sigmasA_col, 1))
    "need to correct units";

  input SItf.ExtraPropertyExtrinsic mCs_guess[nC]
    "Number of fission product atoms per group per volume";

  input Integer i_noGen[:]={0};

  output SItf.ExtraPropertyExtrinsic mCs[nC]
    "0 for an isotope that neither decays nor absorbs neutrons, as it has no equilibrium";

protected
  SItf.ExtraPropertyExtrinsic mCs_start[nC]=mCs_guess;
  Real loss "Decay and absorption per atom";
  Real it=0;
  Real itmax=max(10, nC + 1) "One pass per isotope of a chain, and one that confirms";
  Real error=100;
  Real error_min=1e-10;
  Integer iL "# of l_lambdas entries of the isotopes before j";
  Integer iF "# of f_sigmasA entries of the isotopes before j";
  Real decays "Atoms per second from the decay of the parents";
  Real reactions "Atoms per second and neutron flux from the reactions of the parents";

algorithm
  mCs := mCs_guess;
  while it < itmax and error > error_min loop
    // Loops and counters, not sum(l_lambdas_count[1:j - 1]): in OpenModelica 1.27 the empty range at j = 1 overwrites other inputs
    iL := 0;
    iF := 0;
    for j in 1:nC loop
      decays := 0;
      for k in 1:l_lambdas_count[j] loop
        decays := decays + l_lambdas[iL + k]*mCs[l_lambdas_col[iL + k]];
      end for;
      reactions := 0;
      for k in 1:f_sigmasA_count[j] loop
        reactions := reactions + f_sigmasA[iF + k]*mCs[f_sigmasA_col[iF + k]];
      end for;
      iL := iL + l_lambdas_count[j];
      iF := iF + f_sigmasA_count[j];
      if TRANSFORM.Math.exists(j, i_noGen) then
        mCs[j] := mCs_start[j];
      else
        loss := lambdas[j] + sigmasA[j]*phi;
        if loss > 0 then
          mCs[j] := (decays + reactions*phi)/loss;
        else
          mCs[j] := 0;
        end if;
      end if;
    end for;
    error := 0;
    for j in 1:nC loop
      if mCs[j] > 0 then
        error := error + abs(mCs_start[j] - mCs[j])/mCs[j];
      else
        error := error + abs(mCs_start[j]);
      end if;
    end for;
    mCs_start := mCs;
    it := it + 1;
  end while;
  annotation (Documentation(info="<html>
<p><b>Under construction.</b> This class is still being developed: any release may change, move or remove it without a deprecation period.</p>
</html>"));
end Initial_FissionProducts;
