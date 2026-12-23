within TRANSFORM.Nuclear.ReactorKinetics.Reactivity;
model TraceSubstances
  "Absorption and reactivity model of fluid trace substances"
  import Modelica.Fluid.Types.Dynamics;
  // Fission products
  parameter Integer nV=1 "# of discrete volumes";
  parameter Integer nC=0 "# of trace substances";
  input SI.Power Qs_fission[nV]=fill(1e6/nV, nV)
    "Fission power in each volume, without decay heat"
    annotation (Dialog(group="Inputs"));
  parameter SI.MacroscopicCrossSection SigmaF_start=1
    "Macroscopic fission cross-section of fissile material";
  parameter SItf.NonDim nu_bar_start=2.4 "Neutrons per fission";
  parameter SI.Energy w_f_start=200e6*1.6022e-19 "Energy released per fission";
  input SI.MacroscopicCrossSection dSigmaF=0
    "Change in macroscopic fission cross-section of fissile material"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim dnu_bar=0 "Change in neutrons per fission"
    annotation (Dialog(group="Inputs"));
  input SI.Energy dw_f=0 "Change in energy released per fission"
    annotation (Dialog(group="Inputs"));
  SI.MacroscopicCrossSection SigmaF=SigmaF_start+dSigmaF
    "Macroscopic fission cross-section of fissile material";
  SItf.NonDim nu_bar=nu_bar_start+dnu_bar
                                          "Neutrons per fission";
  SI.Energy w_f=w_f_start+dw_f "Energy released per fission";
  input SItf.ExtraPropertyExtrinsic mCs[nV,nC] = fill(0,nV,nC) "# of atoms of each substance in each volume" annotation(Dialog(group="Inputs: Trace Substance"));
  input SI.Volume[nV] Vs=fill(0.1, nV)
    "Size of each volume, parallel components included; beside solid fuel, that of the fuel"
    annotation (Dialog(group="Inputs: Trace Substance"));
  parameter SI.Area sigmasA_start[nC]=fill(0, nC)
    "Microscopic absorption cross-section";
  input SI.Area dsigmasA[nC]=fill(0, nC)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(group="Inputs: Trace Substance"));
  SI.Area sigmasA[nC]=sigmasA_start+dsigmasA
    "Microscopic absorption cross-section";
  SItf.NeutronFlux phi[nV] "Neutron flux";
  output SItf.ExtraPropertyFlowRate[nV,nC] mC_gens
    "Generation rate by absorption, negative"
    annotation (Dialog(tab="Outputs", enable=false));
  output SItf.NonDim rhos[nV,nC] "Reactivity of each substance if the whole core were like the volume"
    annotation (Dialog(tab="Outputs", enable=false));
equation
  // Additional substances from another source
  for i in 1:nV loop
    phi[i] = Qs_fission[i]/(w_f*SigmaF)/Vs[i];
    for j in 1:nC loop
      mC_gens[i, j] =-sigmasA[j]*mCs[i, j]*Qs_fission[i]/(w_f*SigmaF)/Vs[i];
      rhos[i, j] =-sigmasA[j]*mCs[i, j]/(nu_bar*SigmaF)/Vs[i];
    end for;
  end for;
  annotation (defaultComponentName="traceSubstances",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-38,28},{44,-28}},
          textColor={28,108,200},
          textString="TS")}),
    Documentation(info="<html>
<p>Absorption and reactivity of substances carried by a fluid, such as boron, in volumes where the fission power is given. Their amounts do not change here: add <code>mC_gens</code>, the loss by absorption, to the fluid volumes. <code>rhos</code> of a volume is the reactivity if the whole core were like it: weight it by the share of the volume in the fission power before adding up the volumes.</p>
<p>The substances get the neutron flux of the fissile material, <code>Qs_fission/(w_f*SigmaF*Vs)</code>, so <code>Vs</code> is the volume to which <code>SigmaF</code> belongs: the fluid itself if it carries the fuel, or the fuel beside each fluid volume if the fuel is solid.</p>
</html>"));
end TraceSubstances;
