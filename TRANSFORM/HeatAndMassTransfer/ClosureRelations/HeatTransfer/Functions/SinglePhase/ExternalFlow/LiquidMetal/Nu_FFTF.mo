within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal;
function Nu_FFTF "Kazimi-Carelli | Liquid metal | Flow along rod bundles"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real PDratio "Ratio of rod pitch to rod diameter";
  output SI.NusseltNumber Nu "Nusselt number - S1:Eq. 9.35";
protected
  SI.PecletNumber Pe=TRANSFORM.Utilities.CharacteristicNumbers.PecletNumber(Re,
      Pr);
algorithm
  Nu := 4.0 + 0.16*PDratio^5.0 + 0.33*PDratio^3.8*(Pe/100)^0.86;
  annotation (Documentation(info="<html>
<p>Nusselt number of liquid metal that flows along the rods of a triangular bundle, from the correlation of Kazimi and Carelli [Waltar2012, Eq. 9.35].</p>
<h4>Equations</h4>
<p>With <code>Pe = Re*Pr</code>:</p>
<pre>
Nu = 4 + 0.16*PDratio^5 + 0.33*PDratio^3.8*(Pe/100)^0.86
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For Peclet numbers of 10 to 5000 and pitch-to-diameter ratios of 1.1 to 1.4 [Pfrang2007, p. 5].</li>
</ul>
<h4>References</h4>
<p>[Waltar2012] Waltar, A. E., Todd, D. R. and Tsvetkov, P. V. <i>Fast Spectrum Reactors</i>. Springer, 2012.</p>
<p>[Pfrang2007] Pfrang, W. and Struwe, D. <i>Assessment of Correlations for Heat Transfer to the Coolant for Heavy Liquid Metal Cooled Core Designs</i>. Forschungszentrum Karlsruhe, FZKA 7352, 2007. https://publikationen.bibliothek.kit.edu/270069901</p>
</html>"));
end Nu_FFTF;
