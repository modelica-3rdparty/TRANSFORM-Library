within TRANSFORM.Media.Fluids.NaFZrF4.Utilities;
function eta_T "Dynamic viscosity of the salt NaF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=7.67e-5*exp(3977/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt NaF-ZrF4 (59.5-40.5 mol %), in Pa.s:</p>
<p><code>eta = 7.67e-5*exp(3977/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>From [Williams2006a, Fig. 10], where it is given for 57-43 mol %.</li>
<li>Only for the liquid, above 500 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end eta_T;
