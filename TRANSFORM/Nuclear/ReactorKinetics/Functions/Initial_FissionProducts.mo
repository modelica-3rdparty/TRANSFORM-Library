within TRANSFORM.Nuclear.ReactorKinetics.Functions;
function Initial_FissionProducts "Fission product atoms after operation at a constant fission power, by default at equilibrium"
  input Integer nC "# of fission products";
  input Integer nFS "# of fissile sources";
  input Integer nT
    "# of fission types (e.g., thermal/fast)";
  input Real[nC,nC] parents
    "# of atoms of the row substance per decay of the column one";
  input SItf.NonDim fissionSources_start[nFS]=fill(1/nFS, nFS)
    "Fraction of fissions in each fissile source, sum = 1"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  input SItf.NonDim fissionTypes_start[nFS,nT]=fill(
      1/nT,
      nFS,
      nT)
    "Fraction of each fission type per source, sum(row) = 1"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  input SI.Energy w_f_start=200e6*1.6022e-19 "Energy released per fission"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  input SI.MacroscopicCrossSection SigmaF_start=1
    "Macroscopic fission cross-section of fissile material"
    annotation (Dialog(tab="Initialization", group="Fission Sources"));
  input SI.Area sigmasA_start[nC]
    "Microscopic absorption cross-section"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  input Real fissionYields_start[nC,nFS,nT]
    "# of product atoms per fission, by source and type"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  input SItf.InverseTime lambdas_start[nC]
    "Decay constants for each fission product"
    annotation (Dialog(tab="Initialization", group="Fission Products"));
  input SItf.ExtraPropertyExtrinsic mCs_guess[nC] "Guess of the result, starts the iteration" annotation (Dialog(tab="Initialization"));
  input SI.Power Qs_fission_start=1e6
    "Fission power, without decay heat"
    annotation (Dialog(tab="Initialization"));
  input SI.Volume Vs_start=0.1
    "Fuel volume that holds the fission products"
    annotation (Dialog(tab="Initialization"));
  input SI.Time t_operation(min=0)=Modelica.Constants.inf
    "Time of operation at this power, beginning with fresh fuel; by default endless: equilibrium"
    annotation (Dialog(tab="Initialization"));
    output SItf.ExtraPropertyExtrinsic mCs[nC] "# of atoms of each fission product in the fuel volume; at equilibrium 0 for a product that neither decays nor absorbs neutrons, as it has none";
protected
  SItf.ExtraPropertyExtrinsic mCs_start[nC] = mCs_guess;
  Real loss "Decay and absorption per atom, less the atoms of the same product that a decay gives";
  Real it = 0;
  Real itmax=max(1000, nC + 1) "A chain needs one pass per product and one that confirms, a loop in the data more";
  Real error = 100;
  Real error_min = 1e-10;
  Real gains[nC + 1,nC + 1]=zeros(nC + 1, nC + 1)
    "Net gain of each product (row) per atom of each product (column), in 1/s. Last column: atoms per fission";
  Real transition[nC + 1,nC + 1] "exp(gains*t_operation)";
algorithm
  assert(t_operation >= 0, "t_operation must not be negative.");
  if t_operation < Modelica.Constants.inf then
    for j in 1:nC loop
      for i in 1:nC loop
        gains[j, i] := lambdas_start[i]*parents[j, i];
      end for;
      gains[j, j] := gains[j, j] - lambdas_start[j] - sigmasA_start[j]*Qs_fission_start/(w_f_start*SigmaF_start)/Vs_start;
      gains[j, nC + 1] := sum({fissionSources_start[k]*sum({fissionTypes_start[k, m]*fissionYields_start[j, k, m] for m in 1:nT}) for k in 1:nFS});
    end for;
    // Not integralExp: with decay constants that differ by many orders it subtracts almost equal numbers, and the error grows without bound
    transition := Modelica.Math.Matrices.exp(gains, t_operation);
    mCs := Qs_fission_start/w_f_start*transition[1:nC, nC + 1];
    error := 0;
  end if;
  while it<itmax and error > error_min loop
 for j in 1:nC loop
 loss :=lambdas_start[j]*(1 - parents[j, j]) + sigmasA_start[j]*Qs_fission_start/(w_f_start*SigmaF_start)/Vs_start;
 // Statements, not one expression: Dymola cannot translate an if-expression around these sums
 if loss > 0 then
 mCs[j] :=(Qs_fission_start/w_f_start*sum({fissionSources_start[k]*sum({
      fissionTypes_start[k, m]*fissionYields_start[j, k, m] for m in 1:nT})
      for k in 1:nFS}) + sum({if i == j then 0 else lambdas_start[i]*mCs_start[
      i]*parents[j, i] for i in 1:nC}))/loss;
 else
 mCs[j] :=0;
 end if;
      end for;
 error :=0;
 for j in 1:nC loop
 if mCs[j] > 0 then
 error :=error + abs(mCs_start[j] - mCs[j])/mCs[j];
 else
 error :=error + abs(mCs_start[j]);
 end if;
 end for;
 mCs_start := mCs;
      it :=it + 1;
 end while;
  assert(error <= error_min, "The equilibrium amounts of the products were not found in " + String(itmax) + " passes. Check the parents in the data, or give mCs_start.", AssertionLevel.warning);
  annotation (Documentation(info="<html>
<p>Amounts of fission products after operation at constant power: at equilibrium, when each product is lost as fast as it is made, or after the time <code>t_operation</code> that began with fresh fuel. The kinetics models use it for their default start values.</p>
<h4>Equations</h4>
<pre>F = Qs_fission_start/w_f_start
phi = F/(SigmaF_start*Vs_start)
mCs[j] = (F*yield[j] + sum(lambda[i]*parents[j,i]*mCs[i], i &lt;&gt; j))/(lambda[j]*(1 - parents[j,j]) + sigmaA[j]*phi)</pre>
<p>with the fission rate <code>F</code>, the neutron flux <code>phi</code>, the atoms <code>yield</code> made per fission over all fissile sources and types, the decay constant <code>lambda</code> and the absorption cross-section <code>sigmaA</code>.</p>
<p>After <code>t_operation</code>, the same balance with the change of the amounts in time, solved exactly with a matrix exponential:</p>
<pre>der(mCs[j]) = F*yield[j] + sum(lambda[i]*parents[j,i]*mCs[i]) - (lambda[j] + sigmaA[j]*phi)*mCs[j]</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>A product that neither decays nor absorbs neutrons has no equilibrium: the result is 0. With <code>t_operation</code> it is what this time has made.</li>
<li>Atoms lost by absorption do not become another product.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/Functions/Initial_FissionProducts.html\">Fission products and xenon</a> (web page).</p>
</html>"));
end Initial_FissionProducts;
