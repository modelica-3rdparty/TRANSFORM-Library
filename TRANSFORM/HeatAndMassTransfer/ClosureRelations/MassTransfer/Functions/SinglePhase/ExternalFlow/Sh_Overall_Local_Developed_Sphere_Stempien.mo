within TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Functions.SinglePhase.ExternalFlow;
function Sh_Overall_Local_Developed_Sphere_Stempien "Stempien | Packed bed of spheres | (0.5*Re^0.5 + 0.2*Re^(2/3))*Sc^(1/3)"
  // 22 < Re < 8000. Stempien thesis pg 149-150
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.SchmidtNumber Sc "Schmidt number";
  output SItf.SherwoodNumber Sh "Sherwood number";
algorithm
  Sh := (0.5*Re^0.5+0.2*Re^(2/3))*Sc^(1/3);
  annotation (Documentation(info="<html>
<p>Mean Sherwood number between a fluid and the spheres of a packed bed [Stempien2015, pp. 149-150]. It is the equation of Whitaker for the heat transfer in packed beds [Whitaker1972] with the Schmidt number in place of the Prandtl number, so it is not for a single sphere in a free stream.</p>
<h4>Equations</h4>
<p><code>Sh = (0.5*Re^(1/2) + 0.2*Re^(2/3))*Sc^(1/3)</code>, where for spheres of diameter <code>d</code>, a void fraction <code>eps</code>, the superficial velocity <code>v</code> and the diffusion coefficient <code>D_ab</code> [Sassanis2021, Table 3]</p>
<pre>Re = rho*v*d/(mu*(1 - eps))
Sh = alphaM*d/D_ab*eps/(1 - eps)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers of 22 to 8000.</li>
<li>With the diameter of the sphere alone in <code>Re</code> and <code>Sh</code> the mass transfer coefficient is wrong.</li>
<li>At zero flow the result is zero. Diffusion into a fluid at rest is not included.</li>
</ul>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
<p>[Whitaker1972] Whitaker, S. <i>Forced convection heat transfer correlations for flow in pipes, past flat plates, single cylinders, single spheres, and for flow in packed beds and tube bundles</i>. AIChE Journal 18, 361-371, 1972. https://doi.org/10.1002/aic.690180219</p>
<p>[Sassanis2021] Sassanis, V., Gamet, L., Rolland, M., Ma, R. and Pozzobon, V. <i>Numerical determination of the volumetric heat transfer coefficient in fixed beds of wood chips</i>. Chemical Engineering Journal 417, 128009, 2021. https://doi.org/10.1016/j.cej.2020.128009</p>
</html>"));
end Sh_Overall_Local_Developed_Sphere_Stempien;
