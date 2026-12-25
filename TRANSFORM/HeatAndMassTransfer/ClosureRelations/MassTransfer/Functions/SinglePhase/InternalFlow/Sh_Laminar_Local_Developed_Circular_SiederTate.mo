within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.InternalFlow;
function Sh_Laminar_Local_Developed_Circular_SiederTate "Sieder-Tate | Laminar | 1.86*(Re*Sc*dimension/length)^(1/3), at least 3.66"
  // 13 < Re < 2030. Stempien thesis pg 155-157
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.SchmidtNumber Sc "Schmidt number";
  input SI.Length length "Total pipe length";
  input SI.Length dimension "Pipe diameter";
  output SItf.SherwoodNumber Sh "Sherwood number";
algorithm
  // Below Re*Sc*dimension/length = 1 the lower limit holds in any case: the inner max keeps the infinite slope of the cube root at rest out
  Sh := TRANSFORM.Math.smoothMax_cubic(
    1.86*max(abs(Re)*Sc*dimension/length, 1)^(1/3),
    3.66,
    0.02);
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Mean Sherwood number over the length of a circular pipe with laminar flow, where the concentration profile is still developing [Stempien2015, pp. 155-157]. It is the equation of Sieder and Tate for heat transfer with the Schmidt number in place of the Prandtl number, without the factor for the viscosity at the wall. Where it gives less than 3.66, the value of a long pipe with a uniform concentration at the wall holds [Incropera2007].</p>
<h4>Equations</h4>
<pre>Sh = max(1.86*(abs(Re)*Sc*dimension/length)^(1/3), 3.66)</pre>
<p>A smooth change joins the two within 0.02 of each other; it adds less than 0.1 % there and nothing elsewhere.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The equation of Sieder and Tate is for Reynolds numbers of 13 to 2030.</li>
<li><code>length</code> is the length of the whole pipe, not the distance from the inlet.</li>
<li>The lower limit holds for <code>Re*Sc*dimension/length</code> below about 8, also for a fluid at rest and for reversed flow.</li>
</ul>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
</html>"));
end Sh_Laminar_Local_Developed_Circular_SiederTate;
