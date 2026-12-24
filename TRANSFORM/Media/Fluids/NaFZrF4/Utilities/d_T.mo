within TRANSFORM.Media.Fluids.NaFZrF4.Utilities;
function d_T "Density of the salt NaF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:=-0.889*T+3827;
  annotation (Documentation(info="<html>
<p>Density of the salt NaF-ZrF4 (59.5-40.5 mol %), in kg/m3:</p>
<p><code>d = 3827 - 0.889*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equal to the relation 3584 - 0.889*t with t in degrees Celsius [Williams2006b, Table 3].</li>
<li>Only for the liquid, above 500 &deg;C. The source gives no upper limit.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end d_T;
