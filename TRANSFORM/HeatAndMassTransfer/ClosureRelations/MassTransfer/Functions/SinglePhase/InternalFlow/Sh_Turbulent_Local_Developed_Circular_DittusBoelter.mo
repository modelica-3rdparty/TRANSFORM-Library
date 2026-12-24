within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow;
function Sh_Turbulent_Local_Developed_Circular_DittusBoelter "Dittus Boelter | Turbulent | 0.023*Re^0.8*Sc^0.4"
  // Re > 1e4. Stempien thesis pg 155-157
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.SchmidtNumber Sc "Schmidt number";
  output SItf.SherwoodNumber Sh "Sherwood number";
algorithm
  Sh := 0.023*Re^0.8*Sc^0.4;
  annotation (Documentation(info="<html>
<p>Sherwood number of developed turbulent flow in a circular pipe [Stempien2015, pp. 155-157]. It is the equation of Dittus and Boelter for heat transfer with the Schmidt number in place of the Prandtl number.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers above 10000.</li>
</ul>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
</html>"));
end Sh_Turbulent_Local_Developed_Circular_DittusBoelter;
