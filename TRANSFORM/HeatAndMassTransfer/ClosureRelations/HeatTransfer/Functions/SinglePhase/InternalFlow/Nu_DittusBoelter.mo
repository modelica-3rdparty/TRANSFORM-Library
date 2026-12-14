within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_DittusBoelter
  "Dittus Boelter | Turbulent | A*Re^alpha*Pr^beta"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real A = 0.023 "Multiplication value";
  input Real alpha = 0.8 "Exponent to Reynolds number";
  input Real beta = 0.4 "Exponent to Prandtl number";
  output SI.NusseltNumber Nu "Nusselt number";
algorithm
  Nu := A*Re^alpha*Pr^beta;
  annotation (Documentation(info="<html>
<p>Nusselt number of fully developed turbulent flow in a smooth tube.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers above about 10000 and Prandtl numbers of 0.67 to 100. Within that range the error can still reach +25 % and -40 % [Lienhard2024, p. 368-369].</li>
<li>The default <code>beta = 0.4</code> is for a fluid that is heated. For a fluid that is cooled, set 0.3.</li>
<li>It does not correct for properties that vary across the tube. With a large temperature difference between wall and fluid, use <code>Nu_SiederTate</code> for liquids and <code>Nu_McCarthyWolf</code> for gases.</li>
</ul>
<h4>References</h4>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
</html>"));
end Nu_DittusBoelter;
