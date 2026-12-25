within TRANSFORM.Media.Fluids.KFZrF4.Utilities;
function cp_T "Specific heat capacity of the salt KF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=1051;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt KF-ZrF4 (58-42 mol %), in J/(kg.K):</p>
<p><code>cp = 1051</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant, 0.251 cal/(g.K) from the rule of Dulong and Petit. It is not measured [Williams2006b, Table 4].</li>
<li>Only for the liquid, above 390 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end cp_T;
