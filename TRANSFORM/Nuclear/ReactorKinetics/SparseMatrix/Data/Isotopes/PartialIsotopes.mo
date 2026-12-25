within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes;
partial record PartialIsotopes "Base class for isotope records with sparse chain data"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("", 0) "Names of isotopes" annotation(Evaluate=true, HideArray=true);

  final constant Integer nC=size(extraPropertiesNames, 1) "# of isotopes (e.g., I/Xe)" annotation(Evaluate=true, HideArray=true);
  parameter Integer[nC] SIZZZAAA= fill(0, nC) "Isotope identifiers" annotation(Evaluate=true, HideArray=true);

  constant Real C_nominal[nC] = fill(1e14,nC) "Nominal amounts that scale the isotope balances" annotation(Evaluate=true, HideArray=true);
  constant SI.MolarMass molarMass[nC] "Molar mass";

  constant Integer actinideIndex[:] "Indices of the actinides, which add no reactivity" annotation(Evaluate=true, HideArray=true);
  constant Integer nA = size(actinideIndex,1) "# of isotopes in actinideIndex";

  parameter SItf.InverseTime[nC] lambdas "Decay constants for each isotope" annotation(Evaluate=true, HideArray=true);
  parameter SI.Area sigmasA[nC]
    "Microscopic absorption cross-section" annotation(Evaluate=true, HideArray=true);
  parameter SI.Energy w_c[nC] "Energy released per neutron absorbed" annotation(Evaluate=true, HideArray=true);

  parameter SI.Area sigmasF[nA]
    "Microscopic fission cross-section" annotation(Evaluate=true, HideArray=true);
  parameter SI.Energy w_f[nA] "Energy released per fission" annotation(Evaluate=true, HideArray=true);
  parameter SItf.NonDim nus[1] "Neutrons per fission, one value for all isotopes in actinideIndex"; // todo: need to check this value with and length as length != nA right now

  parameter SI.Energy w_near_decay[nC]=fill(0, nC)
    "Near-field energy released per decay (e.g., beta)" annotation(Evaluate=true, HideArray=true);
  parameter SI.Energy w_far_decay[nC]=fill(0, nC)
    "Far-field energy released per decay (e.g., gamma)" annotation(Evaluate=true, HideArray=true);

  constant Integer l_lambdas_col[:] "Index of the parent isotope of each l_lambdas entry" annotation(Evaluate=true, HideArray=true);
  constant Integer l_lambdas_count[nC] "# of l_lambdas entries of each daughter isotope" annotation(Evaluate=true, HideArray=true);
  parameter Real l_lambdas[size(l_lambdas_col,1)] "Decay constant of the parent times daughters per decay" annotation(Evaluate=true, HideArray=true);

  constant Integer f_sigmasA_col[:] "Index of the parent isotope of each f_sigmasA entry" annotation(Evaluate=true, HideArray=true);
  constant Integer f_sigmasA_count[nC] "# of f_sigmasA entries of each daughter isotope" annotation(Evaluate=true, HideArray=true);
  parameter Real f_sigmasA[size(f_sigmasA_col,1)] "Cross-section of the parent times daughters per reaction" annotation(Evaluate=true, HideArray=true);
  constant Integer transitionMT[size(f_sigmasA_col,1)] "ENDF MT reaction number of each f_sigmasA entry" annotation(Evaluate=true, HideArray=true);

  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the data of many isotopes in which only the reactions that exist are stored. For a chain of hundreds of isotopes this is much smaller than full matrices.</p>
<p>The production of isotope <code>i</code> is given by three arrays:</p>
<ul>
<li><code>l_lambdas_count[i]</code>: number of parents that decay to it.</li>
<li><code>l_lambdas_col</code>: index of each parent, first all parents of isotope 1, then those of isotope 2, and so on.</li>
<li><code>l_lambdas</code>: decay constant of that parent times atoms of the daughter per decay.</li>
</ul>
<p><code>f_sigmasA_count</code>, <code>f_sigmasA_col</code> and <code>f_sigmasA</code> hold the production by neutrons in the same way, with cross-sections, fission included. The losses follow from <code>lambdas</code> and <code>sigmasA</code>; <code>sigmasA</code> must contain the fission cross-section.</p>
<p><code>actinideIndex</code> lists the isotopes that can be split, in the order of <code>sigmasF</code> and <code>w_f</code>.</p>
</html>"));
end PartialIsotopes;
