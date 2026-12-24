within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.LiquidMetal;
function Nu_modifiedSchad "Modified Schad | Liquid metal | Flow along rod bundles"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real PDratio "Ratio of rod pitch to rod diameter";
  output SI.NusseltNumber Nu "Nusselt number - S1:Eq. 9.36";
protected
  SI.PecletNumber Pe=TRANSFORM.Utilities.CharacteristicNumbers.PecletNumber(Re,
      Pr);
algorithm
  Nu := 4.496*(-16.15 + 24.96*PDratio - 8.55*PDratio^2)*(max(150, Pe)/150)^0.3;
  annotation (Documentation(info="<html>
<p>Nusselt number of liquid metal that flows along the rods of a bundle, from the modified correlation of Schad [Waltar2012, Eq. 9.36].</p>
<h4>Equations</h4>
<p>With <code>Pe = Re*Pr</code>:</p>
<pre>
Nu = 4.496*(-16.15 + 24.96*PDratio - 8.55*PDratio^2)*(max(Pe, 150)/150)^0.3
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For Peclet numbers up to 1000. Below 150 the value for 150 is used.</li>
<li>The value falls above a pitch-to-diameter ratio of about 1.46 and is negative above 1.95: do not use it there.</li>
</ul>
<h4>References</h4>
<p>[Waltar2012] Waltar, A. E., Todd, D. R. and Tsvetkov, P. V. <i>Fast Spectrum Reactors</i>. Springer, 2012.</p>
</html>"));
end Nu_modifiedSchad;
