within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow;
function Sh_Laminar_Local_Developed_Circular_SiederTate "Sieder-Tate | Laminar | 1.86*(Re*Sc*dimension/length)^(1/3)"
  // 13 < Re < 2030. Stempien thesis pg 155-157
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.SchmidtNumber Sc "Schmidt number";
  input SI.Length length "Total pipe length";
  input SI.Length dimension "Pipe diameter";
  output SItf.SherwoodNumber Sh "Sherwood number";
algorithm
  Sh := 1.86*Re^(1/3)*Sc^(1/3)*(dimension/length)^(1/3);
  annotation (Documentation(info="<html>
<p>Mean Sherwood number over the length of a circular pipe with laminar flow, where the concentration profile is still developing [Stempien2015, pp. 155-157]. It is the equation of Sieder and Tate for heat transfer with the Schmidt number in place of the Prandtl number, without the factor for the viscosity at the wall.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers of 13 to 2030.</li>
<li><code>length</code> is the length of the whole pipe, not the distance from the inlet.</li>
<li>For <code>Re*Sc*dimension/length</code> below about 8 the result falls under 3.66, the value of a long pipe with a uniform concentration at the wall, and goes to zero with the flow. It is too low there.</li>
</ul>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
</html>"));
end Sh_Laminar_Local_Developed_Circular_SiederTate;
