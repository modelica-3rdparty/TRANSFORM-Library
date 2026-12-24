within TRANSFORM.Media.Fluids.FLiBe.Utilities_FLiBe;
function lambda_T "Thermal conductivity of the salt LiF-BeF2 (FLiBe)"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  // ORNL/TM-2006/12 Eq 6 with Table 8 values put in. See below.
  // lambda := 0.0005*T + 32.0/33.0 - 0.34;
  // Also matches: https://www.researchgate.net/publication/287324762
  lambda:=0.0005*T + 0.63;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt LiF-BeF2 (67-33 mol %), FLiBe, in W/(m.K):</p>
<p><code>lambda = 0.63 + 0.0005*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equation <code>0.0005*T + 32/M - 0.34</code> for halide salts with a molar mass <code>M</code> in g/mol [Williams2006a, Eq. 6], here with 33 g/mol.</li>
<li>A value of 1.0 W/(m.K) was measured at 600 &deg;C, where the equation gives 1.07 [Williams2006a, Table 8].</li>
<li>Only for the liquid, above 460 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end lambda_T;
