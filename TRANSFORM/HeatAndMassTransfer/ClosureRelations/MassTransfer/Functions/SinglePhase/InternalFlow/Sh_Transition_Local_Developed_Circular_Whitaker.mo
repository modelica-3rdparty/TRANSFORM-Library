within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow;
function Sh_Transition_Local_Developed_Circular_Whitaker "Whitaker | Transition | 0.015*Re^0.83*Sc^0.42"
  // 2030 < Re < 1e4. Stempien thesis pg 155-157
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.SchmidtNumber Sc "Schmidt number";
  output SItf.SherwoodNumber Sh "Sherwood number";
algorithm
  Sh := 0.015*Re^0.83*Sc^0.42;
  annotation (Documentation(info="<html>
<p>Sherwood number of developed flow in a circular pipe between laminar and fully turbulent flow [Stempien2015, pp. 155-157]. It is the equation of Whitaker for the heat transfer in turbulent pipe flow [Whitaker1972] with the Schmidt number in place of the Prandtl number, without the factor for the viscosity at the wall. The coefficients were not compared with the original paper.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers of 2030 to 10000.</li>
<li>It does not meet <code>Sh_Laminar_Local_Developed_Circular_SiederTate</code> and <code>Sh_Turbulent_Local_Developed_Circular_DittusBoelter</code> at the ends of this range: a model that changes from one to the other needs a smooth join.</li>
</ul>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
<p>[Whitaker1972] Whitaker, S. <i>Forced convection heat transfer correlations for flow in pipes, past flat plates, single cylinders, single spheres, and for flow in packed beds and tube bundles</i>. AIChE Journal 18, 361-371, 1972. https://doi.org/10.1002/aic.690180219</p>
</html>"));
end Sh_Transition_Local_Developed_Circular_Whitaker;
