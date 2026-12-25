within TRANSFORM.Nuclear.ReactorKinetics.Data;
model summary_traceSubstances "Names and decay data of all trace substances in one order"
  extends TRANSFORM.Icons.Record;
  replaceable record Data_PG =
      TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup
    "Precursor group data" annotation (choicesAllMatching=true);
  Data_PG data_PG "Data of the precursor groups";
  replaceable record Data_FP =
      TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_test
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct
    "Fission product data" annotation (choicesAllMatching=true);
  Data_FP data_FP "Data of the fission products";
  replaceable record Data_TR =
      TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.FLiBe constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.PartialTritium
    "Tritium contributor data" annotation (choicesAllMatching=true);
  Data_TR data_TR "Data of the tritium contributors";
  replaceable record Data_CP =
      TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts.corrosionProduct_1_Cr          constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts.PartialCorrosionProduct
    "Corrosion product data" annotation (choicesAllMatching=true);
  Data_CP data_CP "Data of the corrosion products";
  // Trace Substances
  constant String[:] extraPropertiesNames=cat(
      1,
      data_PG.extraPropertiesNames,
      data_FP.extraPropertiesNames,
      data_TR.extraPropertiesNames,
      data_CP.extraPropertiesNames)
    "Names of all trace substances";
  final constant Integer nC=size(extraPropertiesNames, 1)
    "# of trace substances";
  constant Real C_nominal[nC]=cat(
      1,
      data_PG.C_nominal,
      data_FP.C_nominal,
      data_TR.C_nominal,
      data_CP.C_nominal)
    "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  // Indexing of substance categories
  final constant Integer[2] iPG={1,data_PG.nC}
    "First and last index of precursor groups";
  final constant Integer[2] iFP={iPG[2] + 1,iPG[2] + data_FP.nC}
    "First and last index of fission products";
  final constant Integer[2] iTR={iFP[2] + 1,iFP[2] +data_TR.nC}  "First and last index of tritium contributors";
  final constant Integer[2] iCP={iTR[2] + 1,iTR[2] +data_CP.nC}  "First and last index of corrosion products";
  final constant Integer iH3=TRANSFORM.Utilities.Strings.index("1-H-3", extraPropertiesNames)
    "Index of tritium (1-H-3) among all trace substances"
    annotation (Dialog(tab="Tritium Balance"));
  // Data for entire array of trace substances
  final parameter SItf.InverseTime[nC] lambdas=cat(
      1,
      data_PG.lambdas,
      data_FP.lambdas,
      data_TR.lambdas,
      data_CP.lambdas) "Decay constants for each trace substance";
  final parameter SI.Energy w_near_decay[nC]=cat(
      1,
      data_PG.w_near_decay,
      data_FP.w_near_decay,
      data_TR.w_near_decay,
      data_CP.w_near_decay) "Near-field energy released per decay (e.g., beta)";
  final parameter SI.Energy w_far_decay[nC]=cat(
      1,
      data_PG.w_far_decay,
      data_FP.w_far_decay,
      data_TR.w_far_decay,
      data_CP.w_far_decay) "Far-field energy released per decay (e.g., gamma)";
  constant Real[data_PG.nC,nC] p_PG=cat(
      2,
      data_PG.parents,
      fill(0,data_PG.nC,nC - data_PG.nC)) "Rows of parents for the precursor groups";
  constant Real[data_FP.nC,nC] p_FP=cat(
      2,
      fill(0,data_FP.nC,iFP[1] - 1),
      data_FP.parents,
      fill(0,data_FP.nC,nC - iFP[2])) "Rows of parents for the fission products";
  constant Real p_TR[data_TR.nC,nC]=cat(
      2,
      fill(0,data_TR.nC,iTR[1] - 1),
      data_TR.parents,
      fill(0,data_TR.nC,nC - iTR[2])) "Rows of parents for the tritium contributors";
  constant Real[data_CP.nC,nC] p_CP=cat(
      2,
      fill(0,data_CP.nC,nC -data_CP.nC),data_CP.parents) "Rows of parents for the corrosion products";
  constant Real[nC,nC] parents=cat(
      1,
      p_PG,
      p_FP,p_TR,
      p_CP) "# of atoms of the row substance per decay of the column one";
  annotation (defaultComponentName="summary_data",
  Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Joins the data records of precursor groups, fission products, tritium contributors and corrosion products into arrays over all trace substances, in this order. <code>PointKinetics_L1_atomBased_external</code> contains one as <code>summary_data</code>.</p>
<h4>Contents</h4>
<ul>
<li><code>extraPropertiesNames</code>, <code>C_nominal</code>, <code>lambdas</code>, <code>w_near_decay</code> and <code>w_far_decay</code> have one entry for each of the <code>nC</code> substances.</li>
<li><code>iPG</code>, <code>iFP</code>, <code>iTR</code> and <code>iCP</code> give the first and the last index of each group, <code>iH3</code> the index of tritium.</li>
<li><code>parents[i, j]</code> is the number of atoms of substance <code>i</code> that one decay of substance <code>j</code> makes. With the amounts <code>mCs</code>, the source from decay is <code>parents*(lambdas .* mCs)</code>.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>A decay makes substances of its own group only: the records hold no data for other pairs, which are zero in <code>parents</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Choose the records with <code>Data_PG</code>, <code>Data_FP</code>, <code>Data_TR</code> and <code>Data_CP</code>. A medium that carries the substances takes the same names in the same order.</li>
</ul>
</html>"));
end summary_traceSubstances;
