within TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface;
model Shs_SinglePhase_2Region "User specified Sh | Single phase | 2 regions: laminar, turbulent"
  extends PartialSinglePhase;
  input TRANSFORM.Units.SherwoodNumber Shs_lam[nMT,nSurfaces,nC]={{{
      HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow.Sh_Laminar_Local_Developed_Circular_SiederTate(
      Res[i],
      Scs[i, k],
      sum(dlengths),
      dimensions[i]) for k in 1:nC} for j in 1:nSurfaces} for i in 1:nMT}
    "Laminar Sherwood number" annotation (Dialog(group="Inputs"));
  input TRANSFORM.Units.SherwoodNumber Shs_turb[nMT,nSurfaces,nC]={{{
      HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow.Sh_Turbulent_Local_Developed_Circular_DittusBoelter(
      Res[i], Scs[i, k]) for k in 1:nC} for j in 1:nSurfaces} for i in 1
      :nMT} "Turbulent Sherwood number"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nMT,nSurfaces] L_char=transpose({dimensions for i in 1:
      nSurfaces}) "Characteristic dimension for calculation of alphaM"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nMT loop
    for j in 1:nSurfaces loop
      Shs[i, j, :] = TRANSFORM.Math.spliceTanh(
        Shs_turb[i, j, :],
        Shs_lam[i, j, :],
        Res[i] - Re_center,
        Re_width);
    end for;
  end for;
  for i in 1:nMT loop
    for j in 1:nSurfaces loop
      alphasM[i, j, :] = Shs[i, j, :] .* diffusionCoeff[i].D_abs ./ L_char[i, j];
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Wall mass transfer of trace substances from a laminar and a turbulent Sherwood number, joined smoothly between <code>Re_lam</code> and <code>Re_turb</code>.</p>
<h4>Equations</h4>
<pre>Shs_lam = 1.86*(Re*Sc*dimension/length)^(1/3)
Shs_turb = 0.023*Re^0.8*Sc^0.4</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>length</code> is the length of the whole pipe, not the distance from the inlet: the first segments do not get a higher value.</li>
<li>The laminar value has no lower limit. It falls with the length of the pipe and is zero at zero flow, so a wall takes up nothing from a fluid at rest. Set <code>Shs_lam</code> for such cases.</li>
</ul>
</html>"));
end Shs_SinglePhase_2Region;
