within TRANSFORM.Media.Fluids.FLiBe.Utilities_FLiBe;
function eta_T "Dynamic viscosity of the salt LiF-BeF2 (FLiBe)"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  // ORNL/TM-2006/12 Fig. 10
  // Also matches: https://www.researchgate.net/publication/287324762
  eta:=1.16e-4*exp(3755/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt LiF-BeF2 (67-33 mol %), FLiBe, in Pa.s:</p>
<p><code>eta = 1.16e-4*exp(3755/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The source prints 0.0116 cP as the first factor [Williams2006a, Fig. 10]. That gives a tenth of the 5.6 cP that the same report lists for 700 &deg;C, so 0.116 cP is used here.</li>
<li>Only for the liquid, above 460 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end eta_T;
