within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Nus_SinglePhase_2Region "User specified Nu | Single phase | 2 regions: laminar, turbulent"
  extends PartialSinglePhase;
  input SI.NusseltNumber[nHT,nSurfaces] Nus_lam={{4.36 for j in 1:nSurfaces} for i in 1:nHT} "Laminar Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.NusseltNumber[nHT,nSurfaces] Nus_turb=
      {{TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res[i],
      Prs[i]) for j in 1:nSurfaces} for i in 1:nHT} "Turbulent Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT,nSurfaces] L_char=transpose({dimensions for i in 1:nSurfaces})
    "Characteristic dimension for calculation of alpha"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT,nSurfaces] lambda=transpose({mediaProps.lambda
      for i in 1:nSurfaces}) "Thermal conductivity for calculation of alpha"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      Nus[i, j] = TRANSFORM.Math.spliceTanh(
        Nus_turb[i,j],
        Nus_lam[i,j],
        Res[i] - Re_center,
        Re_width);
    end for;
  end for;
  alphas = Nus.*lambda./L_char;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer from a laminar and a turbulent Nusselt number, joined smoothly between the Reynolds numbers <code>Re_lam</code> and <code>Re_turb</code>.</p>
<h4>Equations</h4>
<pre>Nus_lam = 4.36
Nus_turb = 0.023*Re^0.8*Pr^0.4
alphas = Nus*lambda/L_char</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The defaults are for developed flow in a round tube: 4.36 at a uniform heat flux, and the Dittus-Boelter formula for a fluid that is heated. Its range is on the page of <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter\">Nu_DittusBoelter</a>. Set <code>Nus_lam</code> and <code>Nus_turb</code> for other cases.</li>
<li>The defaults have no factor for the entrance length, where the heat transfer is higher. The equation for rough pipes of <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_Turbulent_Local_Developed\">Nu_Turbulent_Local_Developed</a> has one for turbulent flow, <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_McCarthyWolf\">Nu_McCarthyWolf</a> a constant one.</li>
<li>Between <code>Re_lam</code> and <code>Re_turb</code> the value is a joining curve, not a correlation.</li>
</ul>
</html>"));
end Nus_SinglePhase_2Region;
