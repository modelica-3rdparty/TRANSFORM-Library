within TRANSFORM.Media.Fluids.FLiNaK.Utilities;
function lambda_T "Thermal conductivity of the salt LiF-NaF-KF (FLiNaK)"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=0.0005*T + 0.43;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt LiF-NaF-KF (46.5-11.5-42 mol %), FLiNaK, in W/(m.K):</p>
<p><code>lambda = 0.43 + 0.0005*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equation <code>0.0005*T + 32/M - 0.34</code> for halide salts with a molar mass <code>M</code> in g/mol [Williams2006a, Eq. 6], here with 41.3 g/mol.</li>
<li>A value of 0.60 W/(m.K) was measured at 500 &deg;C, where the equation gives 0.82 [Williams2006a, Table 8].</li>
<li>Only for the liquid, above 454 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end lambda_T;
