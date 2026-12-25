within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model Nus_SinglePhase_2Region "User specified Nu | Single phase | 2 regions: laminar, turbulent"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialSinglePhase;
  input SI.NusseltNumber[nHT] Nus_lam=
      Functions.SinglePhase.InternalFlow.Nu_Laminar_Local_Developed_Circular(
      Res_film,
      Prs_film,
      xs,
      dimensions,
      true) "Laminar Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.NusseltNumber[nHT] Nus_turb=
      Functions.SinglePhase.InternalFlow.Nu_Turbulent_Local_Developed(
      Res_film,
      Prs_film,
      xs,
      dimensions,
      roughnesses) "Turbulent Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT] L_char=dimensions
    "Characteristic dimension for calculation of alpha"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT] lambda=mediums_film.lambda
    "Thermal conductivity for calculation of alpha"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nHT loop
  Nus[i] =  TRANSFORM.Math.spliceTanh(
    Nus_turb[i],
    Nus_lam[i],
    Res_film[i] - Re_center,
    Re_width);
end for;
  alphas = Nus.*lambda./L_char;
  annotation (Documentation(info="<html>
<p>Local heat transfer from a laminar and a turbulent Nusselt number, joined smoothly between <code>Re_lam</code> and <code>Re_turb</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The laminar default is for a round pipe with constant wall temperature. For other cases, set <code>Nus_lam</code>, for example with <code>Nu_Laminar_Local_Developed_Rectangular</code> or with <code>constantTwall = false</code>.</li>
<li>For smooth pipes, with a roughness below 0.09 mm, the turbulent Nusselt number has no factor for the entrance length, where the heat transfer is higher; <code>Nu_Turbulent_Local_Developed</code> has one only for rough pipes. The laminar one has an inlet effect.</li>
<li>Limits of the default Nusselt numbers are on the pages of <code>Nu_Laminar_Local_Developed_Circular</code> and <code>Nu_Turbulent_Local_Developed</code>.</li>
</ul>
</html>"));
end Nus_SinglePhase_2Region;
