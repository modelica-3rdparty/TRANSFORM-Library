within TRANSFORM.Media.Fluids.NaFZrF4.Utilities;
function lambda_T "Thermal conductivity of the salt NaF-ZrF4"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=0.0005*T + 0.0052;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt NaF-ZrF4 (59.5-40.5 mol %), in W/(m.K):</p>
<p><code>lambda = 0.0005*T + 0.0052</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equation <code>0.0005*T + 32/M - 0.34</code> for halide salts with a molar mass <code>M</code> in g/mol [Williams2006a, Eq. 6], here with 92.7 g/mol.</li>
<li>It is not measured. A second estimate in the same table is 0.36 W/(m.K) at 700 &deg;C, where the equation gives 0.49 [Williams2006a, Table 8].</li>
<li>Only for the liquid, above 500 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end lambda_T;
