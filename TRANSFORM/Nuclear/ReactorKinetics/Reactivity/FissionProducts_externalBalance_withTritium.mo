within TRANSFORM.Nuclear.ReactorKinetics.Reactivity;
model FissionProducts_externalBalance_withTritium
  "Fission product and tritium sources and reactivity model"
  import Modelica.Fluid.Types.Dynamics;
  // Fission products
  parameter Integer nV=1 "# of discrete volumes";
  replaceable record Data =
      TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_0
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct
    "Fission product data" annotation (choicesAllMatching=true);
  Data data "Fission product data";
  parameter Integer nC=data.nC "# of fission products";
  parameter Integer nFS=data.nFS "# of fissile sources";
  parameter Integer nT=data.nT
    "# of fission types (e.g., thermal/fast)";
  parameter Real[nC,nC] parents=data.parents
    "# of atoms of the row substance per decay of the column one";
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
  input SI.Power Q_fission=1e6
    "Fission power, without decay heat"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim SF_Q_fission[nV]=fill(1/nV, nV)
    "Fraction of Q_fission in each volume, sum = 1"
    annotation(Dialog(group=
          "Shape Factors"));
  input SI.Volume[nV] Vs=fill(0.1, nV)
    "Size of each volume, parallel components included"
    annotation (Dialog(group="Inputs"));
  SItf.NeutronFlux phi[nV] "Neutron flux";
  SItf.ExtraPropertyFlowRate[nV,nC] mC_gens
    "Net generation rate of each fission product";
  input SItf.ExtraPropertyExtrinsic[nV,nC] mCs={{0 for j in 1:nC} for i in 1:nV}
    "# of atoms of each fission product in each volume"
    annotation (Dialog(group="Inputs"));
  // Tritium Sources
  replaceable record Data_TR =
      TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.tritium_0
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.PartialTritium
    "Tritium contributor data" annotation (choicesAllMatching=true,Dialog(tab="Tritium Balance"));
  Data_TR data_TR "Tritium contributor data";
  parameter Integer nTR = data_TR.nC "# of tritium contributors"
                                                           annotation (Dialog(tab="Tritium Balance"));
  //parameter Integer iH3 = 1 "Index of tritium (1-H-3) in fission products array"annotation (Dialog(tab="Tritium Balance"));
  final parameter Integer iH3 = TRANSFORM.Utilities.Strings.index("1-H-3",data.extraPropertiesNames) "Index of tritium (1-H-3) among the fission products"
                                                                                                                                                         annotation (Dialog(tab="Tritium Balance"));
  parameter Real[nTR,nTR] parents_TR=data_TR.parents
    "# of atoms of the row substance per decay of the column one"
    annotation (Dialog(tab="Tritium Balance"));
  parameter SI.Area sigmasA_TR_start[nTR]=data_TR.sigmasA
    "Microscopic absorption cross-section"
    annotation (Dialog(tab="Tritium Balance"));
  input SI.Area dsigmasA_TR[nTR]=fill(0, nTR)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(group="Inputs: Parameter Change", tab="Tritium Balance"));
  SI.Area sigmasA_TR[nTR]=sigmasA_TR_start + dsigmasA_TR
    "Microscopic absorption cross-section";
  parameter SI.Area sigmasT_TR_start[nTR]=data_TR.sigmasT
    "Microscopic cross-section for tritium generation"
    annotation (Dialog(tab="Tritium Balance"));
  input SI.Area dsigmasT_TR[nTR]=fill(0, nTR)
    "Change in microscopic cross-section for tritium generation"
    annotation (Dialog(group="Inputs: Parameter Change", tab="Tritium Balance"));
  SI.Area sigmasT_TR[nTR]=sigmasT_TR_start + dsigmasT_TR
    "Microscopic cross-section for tritium generation";
  parameter SItf.InverseTime lambdas_TR_start[nTR]=data_TR.lambdas
    "Decay constants for each tritium contributor" annotation (Dialog(tab="Tritium Balance"));
  input SItf.InverseTime dlambdas_TR[nTR]=fill(0,nTR)
    "Change in decay constants for each tritium contributor" annotation (Dialog(group="Inputs: Parameter Change", tab="Tritium Balance"));
  SItf.InverseTime lambdas_TR[nTR]=lambdas_TR_start + dlambdas_TR
    "Decay constants for each tritium contributor";
  input SItf.ExtraPropertyExtrinsic[nV,nTR] mCs_TR={{0 for j in 1:nTR} for i in 1:nV}
    "# of atoms of each tritium contributor in each volume"
    annotation (Dialog(tab="Tritium Balance", group="Inputs"));
  SItf.ExtraPropertyFlowRate mC_gens_H3[nV,nTR]
    "Generation rate of tritium from each contributor";
  output SItf.NonDim rhos[nV,nC] "Reactivity of each fission product"
    annotation (Dialog(tab="Outputs", enable=false));
  output SItf.NonDim[nV,nTR] rhos_TR "Reactivity of each tritium contributor"
    annotation (Dialog(tab="Outputs", enable=false));
  output SItf.ExtraPropertyFlowRate[nV,nTR] mC_gens_TR "Net generation rate of each tritium contributor"
    annotation (Dialog(
      tab="Outputs",
      enable=false));
equation
  assert(nTR == 0 or iH3 > 0, "The tritium made from the contributors of Data_TR (mC_gens_H3) is lost: Data has no fission product named 1-H-3 to take it. Choose fission product data with 1-H-3, such as fissionProducts_H3TeIXe_U235, or tritium_0 as Data_TR if tritium does not matter.",
    AssertionLevel.warning);
  for i in 1:nV loop
    phi[i] =Q_fission*SF_Q_fission[i]/(w_f*SigmaF)/Vs[i];
    for j in 1:nC loop
      mC_gens[i, j] =Q_fission*SF_Q_fission[i]/w_f*sum({fissionSources[k]*sum({
        fissionTypes[k, m]*fissionYields[j, k, m] for m in 1:nT}) for k in 1:
        nFS}) - lambdas[j]*mCs[i, j] + sum(lambdas .* mCs[i, :] .* parents[j, :])
         - sigmasA[j]*mCs[i, j]*Q_fission*SF_Q_fission[i]/(w_f*SigmaF)/Vs[i] + (
        if j == iH3 then sum(mC_gens_H3[i, :]) else 0);
      rhos[i, j] =-sigmasA[j]*mCs[i, j]/(nu_bar*SigmaF)/Vs[i]*SF_Q_fission[i];
    end for;
  end for;
  // Tritium sources from carrier fluid (e.g., FLiBe)
  for i in 1:nV loop
    for j in 1:nTR loop
       mC_gens_TR[i, j] =-lambdas_TR[j]*mCs_TR[i, j] + sum(lambdas_TR .* mCs_TR[
        i, :] .* parents_TR[j, :]) - (sigmasA_TR[j] + sigmasT_TR[j])*mCs_TR[i,
        j]*Q_fission*SF_Q_fission[i]/(w_f*SigmaF)/Vs[i];
      rhos_TR[i,j] =-(sigmasA_TR[j] + sigmasT_TR[j])*mCs_TR[i, j]/(nu_bar*
        SigmaF)/Vs[i]*SF_Q_fission[i];
        end for;
  end for;
  mC_gens_H3 ={{sigmasT_TR[j]*mCs_TR[i, j]*Q_fission*SF_Q_fission[i]/(w_f*
    SigmaF)/Vs[i] for j in 1:nTR} for i in 1:nV};
  annotation (defaultComponentName="fissionProducts",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Bitmap(extent={{-100,-100},{100,100}},
            fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/BatemanEquations.jpg")}),
    Documentation(info="<html>
<p>Sources and reactivity of fission products and tritium contributors whose amounts the surrounding fluid volumes balance. Add <code>mC_gens</code> and <code>mC_gens_TR</code> to those volumes; they already contain decay and absorption.</p>
<ul>
<li>The tritium from the contributors goes to the fission product named <code>1-H-3</code>, so <code>Data</code> needs a product of this name, as in <code>fissionProducts_H3TeIXe_U235</code>. Without one this tritium is lost, and a warning says so.</li>
</ul>
</html>"));
end FissionProducts_externalBalance_withTritium;
