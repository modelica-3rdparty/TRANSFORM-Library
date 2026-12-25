within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped;
model Nus_SinglePhase_2Region "User specified Nu | Single phase | 2 regions: laminar, turbulent"
  extends PartialSinglePhase;
  input SI.NusseltNumber[nSurfaces] Nus_lam={4.36 for i in 1:nSurfaces}
    "Laminar Nusselt number" annotation (Dialog(group="Inputs"));
  input SI.NusseltNumber[nSurfaces] Nus_turb={
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
       Re, Pr) for i in 1:nSurfaces} "Turbulent Nusselt number"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nSurfaces] L_char=fill(dimension, nSurfaces)
    "Characteristic dimension for calculation of alpha"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nSurfaces] lambda=fill(mediaProps.lambda,
      nSurfaces) "Thermal conductivity for calculation of alpha"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nSurfaces loop
    Nus[i] = TRANSFORM.Math.spliceTanh(
      Nus_turb[i],
      Nus_lam[i],
      Re - Re_center,
      Re_width);
  end for;
  alphas = Nus .* lambda ./ L_char;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer between a volume and its walls from a laminar and a turbulent Nusselt number, joined smoothly between the Reynolds numbers <code>Re_lam</code> and <code>Re_turb</code>.</p>
<h4>Equations</h4>
<pre>Nus_lam = 4.36
Nus_turb = 0.023*Re^0.8*Pr^0.4
alphas = Nus*lambda/L_char</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The defaults are for developed flow in a round tube, with the velocity, flow area and dimension that the volume passes on. In a vessel without flow through a tube, set <code>Nus_lam</code> and <code>Nus_turb</code>.</li>
</ul>
</html>"));
end Nus_SinglePhase_2Region;
