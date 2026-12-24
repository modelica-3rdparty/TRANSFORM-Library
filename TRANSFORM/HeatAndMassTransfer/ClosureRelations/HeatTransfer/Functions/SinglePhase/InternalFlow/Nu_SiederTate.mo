within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_SiederTate "Sieder-Tate | Turbulent | A*Re^alpha*Pr^beta*(mu_b/mu_w)^delta"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real R_mu "Bulk-to-wall ratio of dynamic viscosity";
  input Real A = 0.027 "Multiplication value";
  input Real alpha = 0.8 "Exponent to Reynolds number";
  input Real beta = 1/3 "Exponent to Prandtl number";
  input Real delta = 0.14 "Exponent to bulk-to-wall viscosity ratio";
  output SI.NusseltNumber Nu "Nusselt number";
algorithm
  Nu := A*Re^alpha*Pr^beta*R_mu^delta;
  annotation (Documentation(info="<html>
<p>Nusselt number of fully developed turbulent flow in a smooth tube, corrected for the viscosity at the wall. For liquids with a large temperature difference between wall and fluid [Lienhard2024, p. 368].</p>
<h4>Equations</h4>
<p><code>R_mu</code> is the viscosity of the bulk over that at the wall:</p>
<pre>
Nu = A*Re^alpha*Pr^beta*R_mu^delta
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>Re</code> and <code>Pr</code> are taken at the bulk temperature. Only the wall viscosity in <code>R_mu</code> is at the wall temperature.</li>
<li>The default factor <code>A</code> of 0.027 is that of [Rohsenow1998]. Other books give 0.023 [Lienhard2024, Eq. 7.40]. The equation is named after Sieder and Tate; the documentation of <code>ht</code> reports that it is not in their paper of 1936.</li>
</ul>
<h4>References</h4>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
<p>[Rohsenow1998] Rohsenow, W. M., Hartnett, J. P. and Cho, Y. I. <i>Handbook of Heat Transfer</i>, 3rd edition. McGraw-Hill, 1998, as quoted by the Python library <code>ht</code>.</p>
</html>"));
end Nu_SiederTate;
