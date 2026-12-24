within TRANSFORM.Media.Fluids.FLiNaK.Utilities;
function d_T "Density of the salt LiF-NaF-KF (FLiNaK)"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:=-0.73*T+2729;
  annotation (Documentation(info="<html>
<p>Density of the salt LiF-NaF-KF (46.5-11.5-42 mol %), FLiNaK, in kg/m3:</p>
<p><code>d = 2729 - 0.73*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equal to the relation 2530 - 0.73*t with t in degrees Celsius [Williams2006b, Table 3].</li>
<li>Only for the liquid, above 454 &deg;C. The source gives no upper limit.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end d_T;
