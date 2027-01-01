within TRANSFORM.Nuclear.ReactorKinetics.Functions;
function Initial_FissionProducts "Fission product atoms at equilibrium or after a power history"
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
  input Boolean use_history=false
    "= true for the amounts at the end of history, false for the equilibrium at Qs_fission_start"
    annotation (Dialog(tab="Initialization"));
  input Real[:,2] history=fill(0, 0, 2)
    "History of the fission power, beginning with fresh fuel, rows of {time in s, power in W}"
    annotation (Dialog(tab="Initialization"));
    output SItf.ExtraPropertyExtrinsic mCs[nC] "# of atoms of each fission product in the fuel volume; at equilibrium 0 for a product that neither decays nor absorbs neutrons, as it has none";
protected
  SItf.ExtraPropertyExtrinsic mCs_start[nC] = mCs_guess;
  Real loss "Decay and absorption per atom, less the atoms of the same product that a decay gives";
  Real it = 0;
  Real itmax=max(1000, nC + 1) "A chain needs one pass per product and one that confirms, a loop in the data more";
  Real error = 100;
  Real error_min = 1e-10;
  constant Integer nRamp=16 "# of steps in a ramp of the power";
  constant Real ratio=0.75 "Length of each step in a ramp over that of the one before";
  Integer n "# of steps between two points of the history";
  Integer nParts "# of parts of a step";
  Real s0 "Start of a step, as a share of the time between two points";
  Real ds "Length of a step, as a share of the time between two points";
  SI.Time dt "Length of a part of a step";
  SI.Power P0 "Fission power at the start of a part";
  SI.Power P1 "Fission power at the end of a part";
  SI.Power P_absorb "Fission power that gives the flux for the absorption in a part";
  SI.Power P_ref "Largest power of the history, scales the amounts";
  Real yields[nC] "# of atoms per fission over all sources and types";
  Real gains[nC + 2,nC + 2] "Coefficients of the amounts, of the share of the part that has passed and of 1";
  Real x[nC + 2] "Amounts over P_ref/w_f_start, share of the part that has passed and 1";
algorithm
  if use_history and nC > 0 then
    for j in 1:nC loop
      yields[j] := sum({fissionSources_start[k]*sum({fissionTypes_start[k, m]*fissionYields_start[j, k, m] for m in 1:nT}) for k in 1:nFS});
    end for;
    P_ref := 1;
    for i in 1:size(history, 1) loop
      P_ref := max(P_ref, history[i, 2]);
    end for;
    x := zeros(nC + 2);
    x[nC + 2] := 1;
    for i in 1:size(history, 1) - 1 loop
      assert(history[i + 1, 1] >= history[i, 1], "Power history: the times must not fall, but " + String(history[i + 1, 1]) + " s follows " + String(history[i, 1]) + " s");
      // Without absorption, or at constant power, one step is exact. In a ramp the absorption changes: each step has
      // two halves, with the flux at 1/6 and at 5/6 of the step, which is of fourth order (Magnus method)
      if history[i + 1, 2] == history[i, 2] or max(sigmasA_start) <= 0 then
        n := 1;
        nParts := 1;
      else
        n := nRamp;
        nParts := 2;
      end if;
      for m in 1:n loop
        s0 := (1 - ratio^(m - 1))/(1 - ratio^n);
        ds := (1 - ratio^m)/(1 - ratio^n) - s0;
        dt := ds/nParts*(history[i + 1, 1] - history[i, 1]);
        if dt > 0 then
          for part in 1:nParts loop
            P0 := history[i, 2] + (s0 + ds*(part - 1)/nParts)*(history[i + 1, 2] - history[i, 2]);
            P1 := history[i, 2] + (s0 + ds*part/nParts)*(history[i + 1, 2] - history[i, 2]);
            P_absorb := history[i, 2] + (s0 + ds*(4*part - 3)/6)*(history[i + 1, 2] - history[i, 2]);
            gains := zeros(nC + 2, nC + 2);
            for j in 1:nC loop
              for k in 1:nC loop
                gains[j, k] := lambdas_start[k]*parents[j, k];
              end for;
              gains[j, j] := gains[j, j] - lambdas_start[j] - sigmasA_start[j]*P_absorb/(w_f_start*SigmaF_start)/Vs_start;
              gains[j, nC + 1] := yields[j]*(P1 - P0)/P_ref;
              gains[j, nC + 2] := yields[j]*P0/P_ref;
            end for;
            gains[nC + 1, nC + 2] := 1/dt;
            x[nC + 1] := 0;
            // Not integralExp: with decay constants that differ by many orders it subtracts almost equal numbers, and the error grows without bound
            x := Modelica.Math.Matrices.exp(gains, dt)*x;
          end for;
        end if;
      end for;
    end for;
    mCs := x[1:nC]*P_ref/w_f_start;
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
<p>Amounts of fission products after long operation at constant power, when each product is lost as fast as it is made. The kinetics models use it for their default start values.</p>
<h4>Equations</h4>
<pre>F = Qs_fission_start/w_f_start
phi = F/(SigmaF_start*Vs_start)
mCs[j] = (F*yield[j] + sum(lambda[i]*parents[j,i]*mCs[i], i &lt;&gt; j))/(lambda[j]*(1 - parents[j,j]) + sigmaA[j]*phi)</pre>
<p>with the fission rate <code>F</code>, the neutron flux <code>phi</code>, the atoms <code>yield</code> made per fission over all fissile sources and types, the decay constant <code>lambda</code> and the absorption cross-section <code>sigmaA</code>.</p>
<p>With <code>use_history</code>, the amounts at the end of a power history that begins with fresh fuel. Between two points the fission power is linear. The equation is solved with matrix exponentials:</p>
<pre>der(mCs[j]) = F*yield[j] + sum(lambda[i]*parents[j,i]*mCs[i]) - (lambda[j] + sigmaA[j]*phi)*mCs[j]</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>A history of steps and constant power gives the exact solution. In a ramp, products that absorb neutrons and those made from them are a close approximation.</li>
<li>The cross-sections, the yields and the fissile sources are the same during the whole history.</li>
<li>A product that neither decays nor absorbs neutrons has no equilibrium: the result is 0. With a history it is what this history has made.</li>
<li>Atoms lost by absorption do not become another product.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/Functions/Initial_FissionProducts.html\">Fission products and xenon</a> (web page).</p>
</html>"));
end Initial_FissionProducts;
