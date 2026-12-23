within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal;
function Nu_GraberRieger "Graber-Rieger | Liquid metal | Flow along rod bundles"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real PDratio "Ratio of rod pitch to rod diameter";
  output SI.NusseltNumber Nu "Nusselt number - S1:Eq. 9.34";
protected
  SI.PecletNumber Pe=TRANSFORM.Utilities.CharacteristicNumbers.PecletNumber(Re,
      Pr);
algorithm
  Nu :=0.25 + 6.2*PDratio + (0.032*PDratio - 0.007)*Pe^(0.8 - 0.024*PDratio);
  annotation (Documentation(info="<html>
<p>Nusselt number of liquid metal that flows along the rods of a triangular bundle, from the correlation of Graber and Rieger [Waltar2012, Eq. 9.34].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Peclet numbers of 150 to 4000 and pitch-to-diameter ratios of 1.2 to 2.0 [Pfrang2007, p. 4].</li>
</ul>
<h4>References</h4>
<p>[Waltar2012] Waltar, A. E., Todd, D. R. and Tsvetkov, P. V. <i>Fast Spectrum Reactors</i>. Springer, 2012.</p>
<p>[Pfrang2007] Pfrang, W. and Struwe, D. <i>Assessment of Correlations for Heat Transfer to the Coolant for Heavy Liquid Metal Cooled Core Designs</i>. Forschungszentrum Karlsruhe, FZKA 7352, 2007. https://publikationen.bibliothek.kit.edu/270069901</p>
</html>"));
end Nu_GraberRieger;
