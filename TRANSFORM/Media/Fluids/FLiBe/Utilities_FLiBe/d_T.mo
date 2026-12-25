within TRANSFORM.Media.Fluids.FLiBe.Utilities_FLiBe;
function d_T "Density of the salt LiF-BeF2 (FLiBe)"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  // ORNL/TM-2006/12 Not clear where this came from but it seems to be accurate as written when compared to the results from . Eq 1 (Table 4)
  // Also matches: https://www.researchgate.net/publication/287324762
  // Table 4: d := -0.488*(T-273.15) + 2280;
  d:=-0.4884*T+2413;
  annotation (Documentation(info="<html>
<p>Density of the salt LiF-BeF2 (67-33 mol %), FLiBe, in kg/m3:</p>
<p><code>d = 2413 - 0.4884*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Equal to the relation 2280 - 0.488*t for 66-34 mol %, with t in degrees Celsius, within 0.1 % [Williams2006a, Table 4].</li>
<li>Only for the liquid, above 460 &deg;C. The source gives no upper limit.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end d_T;
