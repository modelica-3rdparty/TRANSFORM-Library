within TRANSFORM.Media.Fluids.FLiNaK.Utilities;
function eta_T "Dynamic viscosity of the salt LiF-NaF-KF (FLiNaK)"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=4e-5*exp(4170/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt LiF-NaF-KF (46.5-11.5-42 mol %), FLiNaK, in Pa.s:</p>
<p><code>eta = 4e-5*exp(4170/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>From [Williams2006b, Fig. 11].</li>
<li>Only for the liquid, above 454 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end eta_T;
