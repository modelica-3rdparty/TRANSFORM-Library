within TRANSFORM.Media.Fluids.NaFZrF4.Utilities;
function cp_T "Specific heat capacity of the salt NaF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=1172;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt NaF-ZrF4 (59.5-40.5 mol %), in J/(kg.K):</p>
<p><code>cp = 1172</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant, 0.28 cal/(g.K) measured at 700 &deg;C [Williams2006b, Table 4].</li>
<li>Only for the liquid, above 500 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end cp_T;
