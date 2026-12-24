within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
function Konkov_quality "Kon'kov | Quality at dryout | Round tubes, water"
  input SI.Pressure p "Pressure";
  input SItf.MassFlux G "Mass flux";
  input SI.Length D "Diameter";
  input SI.HeatFlux q_flux=5e5 "Heat flux";
  output SItf.NonDim x_CHF "Critical quality prediction";
protected
  Real f "Effect of the pressure";
algorithm
  // The lowest of the three laws applies: they are for 4.9 to 29.4, 29.4 to 98 and 98 to 196 bar and cross near these limits
  f := min(10.795*exp(1.715e-7*p), min(19.398*exp(-2.55e-8*p), 32.302*exp(-7.95e-8*p)));
  x_CHF := f/(max(abs(G), 1)^(1/3)*(1000*D)^0.07*(max(abs(q_flux), 1)/1000)^0.125);
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Steam quality at which the liquid film on the wall of a heated tube dries out, from the correlation of Kon'kov [IA0003, Eq. 3-2], solved for the quality.</p>
<h4>Equations</h4>
<pre>
q = C*x_CHF^(-8)*G^(-2.664)*(1000*D)^(-0.56)*exp(b*p),   q in kW/m2, p in bar
</pre>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Pressure</th><th>C</th><th>b</th></tr>
<tr><td>4.9 to 29.4 bar</td><td>1.8447e8</td><td>0.1372</td></tr>
<tr><td>29.4 to 98 bar</td><td>2.0048e10</td><td>-0.0204</td></tr>
<tr><td>98 to 196 bar</td><td>1.1853e12</td><td>-0.0636</td></tr>
</table>
<h4>Assumptions and limits</h4>
<ul>
<li>For water in tubes of 4 to 32 mm, mass fluxes of 200 to 5000 kg/(m2.s), heat fluxes below 1200 kW/m2 and the pressures of the table. At higher heat flux the quality at dryout is lower than calculated.</li>
<li>For dryout of an annular film only. Departure from nucleate boiling, at low quality, is another limit: see <code>EPRI_flux</code>.</li>
<li>Outside the pressures of the table the nearest law goes on. The lowest of the three laws applies, so that the result has no steps.</li>
<li>The source prints -0.00636 for the last <code>b</code>. This is taken as a misprint of -0.0636, with which the laws meet at 98 bar.</li>
<li>The result can be larger than 1 at low mass flux: limit it where it is used. Below 1 kg/(m2.s) it stays constant.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The heat flux acts only with the power 1/8, so a typical value is enough. The default is 500 kW/m2.</li>
<li>For rod bundles use <code>EPRI_quality</code>.</li>
</ul>
<h4>References</h4>
<p>[IA0003] Koehler, W. and Hein, D. <i>Influence of the Wetting State of a Heated Surface on Heat Transfer and Pressure Loss in an Evaporator Tube</i>. NUREG/IA-0003, 1986.</p>
</html>"));
end Konkov_quality;
