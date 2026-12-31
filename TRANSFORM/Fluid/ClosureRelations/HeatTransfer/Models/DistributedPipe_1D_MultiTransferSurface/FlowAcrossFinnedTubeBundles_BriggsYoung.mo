within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model FlowAcrossFinnedTubeBundles_BriggsYoung "Briggs and Young | Flow across staggered tube bundles with round fins, with the fin efficiency"
  extends PartialSinglePhase;
  input SI.Length D "Outer diameter of the tubes without fins" annotation(Dialog(group="Inputs"));
  input SI.Length D_fin "Outer diameter of the fins" annotation(Dialog(group="Inputs"));
  input SI.Length th_fin "Fin thickness" annotation(Dialog(group="Inputs"));
  input SI.Length pitch_fin "Distance between fin centers along the tube" annotation(Dialog(group="Inputs"));
  input SI.Length S_T "Transverse (within same row) tube pitch" annotation(Dialog(group="Inputs"));
  input SI.Length S_L "Longitudinal (between rows) tube pitch" annotation(Dialog(group="Inputs"));
  input SI.ThermalConductivity lambda_fin "Thermal conductivity of the fins" annotation(Dialog(group="Inputs"));
  SI.CoefficientOfHeatTransfer alphas_fin[nHT] "Heat transfer coefficient on the fins and the open tube";
  SItf.NonDim ratio_area[nHT]={finEfficiency[i].surfaceArea_total/finEfficiency[i].surfaceArea_pitch for i in 1:nHT} "Surface of fins and open tube over that of the tube without fins";
  TRANSFORM.HeatAndMassTransfer.FinEfficiency.RectangleAnnular finEfficiency[nHT](
    alpha=alphas_fin,
    each lambda=lambda_fin,
    each r_inner=0.5*D,
    each r_outer=0.5*D_fin,
    each th=th_fin,
    each pitch=pitch_fin) "Fins" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation
  for i in 1:nHT loop
    alphas_fin[i] = Nus[i, 1]*mediaProps[i].lambda/D;
    for j in 1:nSurfaces loop
      Nus[i, j] = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BriggsYoung_FlowAcrossFinnedTubeBanks(
        Res[i]*D/dimensions[i], Prs[i], D, D_fin, th_fin, pitch_fin, S_T, S_L);
      alphas[i, j] = alphas_fin[i]*finEfficiency[i].eta_overall*ratio_area[i];
    end for;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow of air or another gas across a staggered bundle of tubes with round fins, as in an air cooler. The heat transfer on the fins follows from the correlation of Briggs and Young, whose range is on the page of the function <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BriggsYoung_FlowAcrossFinnedTubeBanks\">Nu_BriggsYoung_FlowAcrossFinnedTubeBanks</a>, and the fin efficiency from <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.FinEfficiency.RectangleAnnular\">RectangleAnnular</a>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The velocity is taken as the one in front of the bundle and is scaled up to the narrowest gap. The flow area of the geometry therefore has to be the full area in front of the bundle, with nothing taken off for the tubes.</li>
<li>The fins touch the tube without a thermal resistance. Add one with <code>Rs_add</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The surface area in the geometry is the outside of the tubes <b>without</b> fins, the default of the geometries <code>GenericHX</code> and <code>StraightPipeHX</code>. In the geometry of a pipe it has to be set. <code>alphas</code> belongs to it: the area and the efficiency of the fins are in <code>alphas</code>. The coefficient on the fins is <code>alphas_fin</code>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/FlowAcrossFinnedTubeBundles_BriggsYoung.html\">Heat transfer across a bank of finned tubes (Briggs and Young)</a> (web page).</p>
</html>"));
end FlowAcrossFinnedTubeBundles_BriggsYoung;
