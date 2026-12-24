within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Distributed;
model Isotopes_external_sparseMatrix "Isotopes | Sources and reactivity"
  extends PartialIsotopesExternal;

  parameter Boolean use_noGen=false
    "= true to hold the isotopes in i_noGen constant" annotation (Evaluate=true);
  parameter Integer i_noGen[:]=data.actinideIndex "Indices of the isotopes held constant if use_noGen";

protected
  final parameter Integer l_lambdas_count_sum[nC]={sum(data.l_lambdas_count[1:j - 1])
      for j in 1:nC} annotation (Evaluate=true);
  final parameter Integer f_sigmasA_count_sum[nC]={sum(data.f_sigmasA_count[1:j - 1])
      for j in 1:nC} annotation (Evaluate=true);

  Real SigmaA[nV] = {sum({data.nus[1]*data.sigmasF[k]*mCs[i,data.actinideIndex[k]] for k in 1:data.nA}) for i in 1:nV};
  Real P_Q = sum(SigmaA[i]*phis_Q[i] for i in 1:nV) "Fission neutrons of all volumes per unit of Q_fission";
equation
  for i in 1:nV loop
    for j in 1:nC loop
      if use_noGen then
        //if Modelica.Math.Vectors.find(j,i_noGen)>0 then // alternative function
        if TRANSFORM.Math.exists(j, i_noGen) then
          mC_gens[i, j] = 0.0;
        else
          mC_gens[i, j] = sum({data.l_lambdas[l_lambdas_count_sum[j] + k]*mCs[i,
            data.l_lambdas_col[l_lambdas_count_sum[j] + k]] for k in 1:data.l_lambdas_count[
            j]}) - data.lambdas[j]*mCs[i, j] + sum({data.f_sigmasA[
            f_sigmasA_count_sum[j] + k]*mCs[i, data.f_sigmasA_col[
            f_sigmasA_count_sum[j] + k]] for k in 1:data.f_sigmasA_count[j]})*
            phi[i] - data.sigmasA[j]*mCs[i, j]*phi[i];
        end if;
      else
        // exactly as above just repeated
        mC_gens[i, j] = sum({data.l_lambdas[l_lambdas_count_sum[j] + k]*mCs[i,
          data.l_lambdas_col[l_lambdas_count_sum[j] + k]] for k in 1:data.l_lambdas_count[
          j]}) - data.lambdas[j]*mCs[i, j] + sum({data.f_sigmasA[
          f_sigmasA_count_sum[j] + k]*mCs[i, data.f_sigmasA_col[
          f_sigmasA_count_sum[j] + k]] for k in 1:data.f_sigmasA_count[j]})*phi[
          i] - data.sigmasA[j]*mCs[i, j]*phi[i];
      end if;
    // this seems correct for poisons which start with a concentration of zero.
    // for simplicity, actinides will be neglected for reactivity feedback
    // shift to transport driven power is advisable to keep the solution tractable
    // rho = (fprime-f)/fprime yields the below (assuming mCs for absorbption is very small)
     if TRANSFORM.Math.exists(j,data.actinideIndex) then
       rhos[i,j] = 0.0;
     else
       rhos[i,j] = -data.sigmasA[j]*mCs[i,j]*phis_Q[i]/P_Q;
     end if;
    end for;
  end for;

  annotation (defaultComponentName="reactivity", Icon(coordinateSystem(
          preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>Sources and reactivity of isotopes, fissile ones included, whose amounts the surrounding fluid volumes balance. The data name only the parents that each isotope has, not a full matrix of parents and products.</p>
<h4>Equations</h4>
<pre>phi[i] = Q_fission*SF_Q_fission[i]/(sum(w_f*sigmasF*N_fuel) + sum(w_c*sigmasA*N))
mC_gens = decay of parents + phi[i]*reactions of parents - (lambdas + sigmasA*phi[i])*N
rhos[i,:] = -phi[i]*sigmasA*N/P
P = sum(phi[i]*nu*sum(sigmasF*N_fuel))</pre>
<p>with the atoms <code>N</code> of each isotope in the volume <code>i</code>, <code>N_fuel</code> of the fissile ones, and the fission neutrons <code>P</code> of all volumes. The reactivity of an isotope is the number of neutrons that it absorbs per fission neutron.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The isotopes in <code>actinideIndex</code> of the data add no reactivity.</li>
<li>The first value of <code>nus</code> holds for all fissile isotopes.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Add <code>mC_gens</code> to the volumes, and no other decay there: it contains decay and absorption.</li>
<li>Every volume needs fissile atoms, also one without a share of the power. Without them, and without isotopes that release the energy <code>w_c</code> when they absorb neutrons, the neutron flux is undefined and the run stops with a message.</li>
<li>With <code>use_noGen = true</code> the isotopes in <code>i_noGen</code> have no source and no loss. Use it to keep the fuel constant.</li>
</ul>
</html>"));
end Isotopes_external_sparseMatrix;
