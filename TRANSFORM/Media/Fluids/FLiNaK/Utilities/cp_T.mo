within TRANSFORM.Media.Fluids.FLiNaK.Utilities;
function cp_T "Specific heat capacity of the salt LiF-NaF-KF (FLiNaK)"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=2010;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt LiF-NaF-KF (46.5-11.5-42 mol %), FLiNaK, in J/(kg.K):</p>
<p><code>cp = 2010</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant, 0.48 cal/(g.K) measured at 700 &deg;C [Williams2006b, Table 4]. An earlier report of the same author gives 0.45, 6 % less [Williams2006a, Table 7].</li>
<li>Only for the liquid, above 454 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end cp_T;
