within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped;
model Isotopes_sparseMatrix "Isotopes | Balance and reactivity"
import Modelica.Fluid.Types.Dynamics;

extends PartialIsotopes(
  final isConstant={use_noGen and TRANSFORM.Math.exists(j, i_noGen) for j in 1:nC},
  rhos_start = {-data.sigmasA[j]*mCs_start[j]/SigmaA_start for j in 1:nC});

    //todo: steady-state calculation for start?
  //    parameter SIadd.ExtraPropertyExtrinsic mCs_start2[nC]=
  //        Functions.Initial_FissionProducts(
  //        nC=nC,
  //        phi=Q_fission_start/(w_f_start*SigmaF_start)/V_start,
  //        lambdas=data.lambdas,
  //        l_lambdas_col=data.l_lambdas_col,
  //        l_lambdas_count=data.l_lambdas_count,
  //        l_lambdas=data.l_lambdas,
  //        sigmasA=data.sigmasA,
  //        f_sigmasA_col=data.f_sigmasA_col,
  //        f_sigmasA_count=data.f_sigmasA_count,
  //        f_sigmasA=data.f_sigmasA,
  //        mCs_guess=mCs_start) "Number of isotope atoms per group"
  //      annotation (Dialog(tab="Initialization"));

  parameter Boolean use_noGen=false
    "= true to hold the isotopes in i_noGen constant" annotation (Evaluate=true);
  parameter Integer i_noGen[:]=data.actinideIndex "Indices of the isotopes held constant if use_noGen";

protected
  final parameter Integer l_lambdas_count_sum[nC]={sum(data.l_lambdas_count[1:j - 1])
      for j in 1:nC} annotation (Evaluate=true);
  final parameter Integer f_sigmasA_count_sum[nC]={sum(data.f_sigmasA_count[1:j - 1])
      for j in 1:nC} annotation (Evaluate=true);

  final parameter Real SigmaA_start=TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Functions.fissileAmount(
    sum(data.nus[1]*data.sigmasF[k]*mCs_start[data.actinideIndex[k]] for k in 1:data.nA)) "SigmaA at the start; the function stops the run if it is zero";
  Real SigmaA = sum({data.nus[1]*data.sigmasF[k]*mCs[data.actinideIndex[k]] for k in 1:data.nA});

equation
  for j in 1:nC loop
    if use_noGen then
      if TRANSFORM.Math.exists(j, i_noGen) then
        // Held constant: with a steady balance the amount is fixed instead, as a fuel isotope that only depletes has no steady state
        if traceDynamics == Dynamics.SteadyState then
          mCs[j] = mCs_start[j];
        else
          mC_gens[j] = 0.0;
        end if;
      else
        mC_gens[j] = sum({data.l_lambdas[l_lambdas_count_sum[j] + k]
          *mCs[data.l_lambdas_col[l_lambdas_count_sum[j] + k]] for
          k in 1:data.l_lambdas_count[j]}) - data.lambdas[j]*mCs[j] + sum({data.f_sigmasA[
          f_sigmasA_count_sum[j] + k]*mCs[data.f_sigmasA_col[f_sigmasA_count_sum[j] + k]] for k in 1:data.f_sigmasA_count[
          j]})*phi - data.sigmasA[j]*mCs[j]*phi;
      end if;
    else
      // exactly as above just repeated
        mC_gens[j] = sum({data.l_lambdas[l_lambdas_count_sum[j] + k]
          *mCs[data.l_lambdas_col[l_lambdas_count_sum[j] + k]] for
          k in 1:data.l_lambdas_count[j]}) - data.lambdas[j]*mCs[j] + sum({data.f_sigmasA[
          f_sigmasA_count_sum[j] + k]*mCs[data.f_sigmasA_col[f_sigmasA_count_sum[j] + k]] for k in 1:data.f_sigmasA_count[
          j]})*phi - data.sigmasA[j]*mCs[j]*phi;
    end if;
    // this seems correct for poisons which start with a concentration of zero.
    // for simplicity, actinides will be neglected for reactivity feedback
    // shift to transport driven power is advisable to keep the solution tractable
    // rho = (fprime-f)/fprime yields the below (assuming mCs for absorbption is very small)
    if TRANSFORM.Math.exists(j,data.actinideIndex) then
      rhos[j] = 0.0;
    else
      rhos[j] = -data.sigmasA[j]*mCs[j]/SigmaA;
    end if;

  end for;

  annotation (defaultComponentName="reactivity", Icon(coordinateSystem(
          preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>Balance and reactivity of isotopes, fissile ones included, that stay in the fuel, all at one neutron flux. The data name only the parents that each isotope has, not a full matrix of parents and products.</p>
<h4>Equations</h4>
<pre>phi = Q_fission/(sum(w_f*sigmasF*N_fuel) + sum(w_c*sigmasA*N))
mC_gens = decay of parents + phi*reactions of parents - (lambdas + sigmasA*phi)*N
rhos = -sigmasA*N/(nu*sum(sigmasF*N_fuel))</pre>
<p>with the atoms <code>N</code> of each isotope and <code>N_fuel</code> of the fissile ones.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The isotopes in <code>actinideIndex</code> of the data add no reactivity.</li>
<li>The first value of <code>nus</code> holds for all fissile isotopes.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give the atoms of the fissile isotopes in <code>mCs_start</code>: without them the neutron flux is undefined, and the run stops with a message.</li>
<li>With <code>use_noGen = true</code> the isotopes in <code>i_noGen</code> keep their amounts. A steady balance needs this for the fuel, which otherwise is only used up.</li>
</ul>
</html>"));
end Isotopes_sparseMatrix;
