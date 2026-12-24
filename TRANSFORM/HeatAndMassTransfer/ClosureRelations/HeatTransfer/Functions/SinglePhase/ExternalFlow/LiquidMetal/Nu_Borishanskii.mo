within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal;
function Nu_Borishanskii "Borishanskii | Liquid metal | Flow along rod bundles"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real PDratio "Ratio of rod pitch to rod diameter";
  output SI.NusseltNumber Nu "Nusselt number - S1:Eq. 9.33";
protected
  SI.PecletNumber Pe=TRANSFORM.Utilities.CharacteristicNumbers.PecletNumber(Re,
      Pr);
algorithm
  Nu := 24.15*log10(-8.12 + 12.76*PDratio - 3.65*PDratio^2) + 0.0174*(1 -
    exp(-6*(PDratio - 1)))*(max(0, Pe - 200))^0.9;
  annotation (Documentation(info="<html>
<p>Nusselt number of liquid metal that flows along the rods of a triangular bundle, from the correlation of Borishanskii [Waltar2012, Eq. 9.33].</p>
<h4>Equations</h4>
<p>With <code>Pe = Re*Pr</code>, and the second term only above <code>Pe</code> = 200:</p>
<pre>
Nu = 24.15*log10(-8.12 + 12.76*PDratio - 3.65*PDratio^2)
     + 0.0174*(1 - exp(-6*(PDratio - 1)))*(Pe - 200)^0.9
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For Peclet numbers up to 2200 and pitch-to-diameter ratios of 1.1 to 1.5 [Pfrang2007, p. 3].</li>
</ul>
<h4>References</h4>
<p>[Waltar2012] Waltar, A. E., Todd, D. R. and Tsvetkov, P. V. <i>Fast Spectrum Reactors</i>. Springer, 2012.</p>
<p>[Pfrang2007] Pfrang, W. and Struwe, D. <i>Assessment of Correlations for Heat Transfer to the Coolant for Heavy Liquid Metal Cooled Core Designs</i>. Forschungszentrum Karlsruhe, FZKA 7352, 2007. https://publikationen.bibliothek.kit.edu/270069901</p>
</html>"));
end Nu_Borishanskii;
