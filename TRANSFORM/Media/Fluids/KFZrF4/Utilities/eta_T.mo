within TRANSFORM.Media.Fluids.KFZrF4.Utilities;
function eta_T "Dynamic viscosity of the salt KF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=1.59e-4*exp(3179/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt KF-ZrF4 (58-42 mol %), in Pa.s:</p>
<p><code>eta = 1.59e-4*exp(3179/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The source prints 0.0159 cP as the first factor [Williams2006a, Fig. 10]. That gives a tenth of the viscosity of the similar salts in the same report, for example 5.1 cP for NaF-ZrF4 at 700 &deg;C, so 0.159 cP is used here.</li>
<li>Only for the liquid, above 390 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end eta_T;
