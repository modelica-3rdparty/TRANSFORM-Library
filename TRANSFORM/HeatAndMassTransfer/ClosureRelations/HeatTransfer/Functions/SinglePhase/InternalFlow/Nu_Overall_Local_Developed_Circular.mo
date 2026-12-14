within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_Overall_Local_Developed_Circular "Laminar and turbulent | Local | Circular pipe"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.Length x "Distance from the start of heat transfer";
  input SI.Length dimension
    "Characteristic dimension (e.g., hydraulic diameter)";
  input SI.Height roughness=2.5e-5 "Average height of surface asperities";
  input Boolean constantTwall=true
    "= true for constant wall temperature, false constant heat flux, laminar only";
  output SI.NusseltNumber Nu "Nusselt number";
protected
  SI.NusseltNumber Nu_lam "Laminar Nusselt number";
  SI.NusseltNumber Nu_turb "Turbulent Nusselt number";
algorithm
  Nu_lam := Nu_Laminar_Local_Developed_Circular(
    Re,
    Pr,
    x,
    dimension,
    constantTwall);
  Nu_turb :=Nu_Turbulent_Local_Developed(
    Re,
    Pr,
    x,
    dimension,
    roughness);
  // Transition region from 2300 < Re < 1e4 with center at 6150
  Nu := TRANSFORM.Math.spliceTanh(
    Nu_turb,
    Nu_lam,
    Re - 6150,
    3850);
  annotation (Documentation(info="<html>
<p><code>Nu_Laminar_Local_Developed_Circular</code> and <code>Nu_Turbulent_Local_Developed</code>, joined smoothly between Reynolds numbers of 2300 and 10000. Their limits are on their pages.</p>
<p>The model <code>HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region</code> joins the same functions between <code>Re_lam</code> and <code>Re_turb</code>, 2300 and 4000 by default: between 2300 and 10000 the two give different values.</p>
</html>"));
end Nu_Overall_Local_Developed_Circular;
