within TRANSFORM.Media.Fluids.FLiBe.Utilities_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
function d_T "Density of the salt LiF-BeF2-ZrF4-UF4"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:= (2.575-5.13e-4*(T-273.15))*1000;
  annotation (Documentation(info="<html>
<p>Density of the fuel salt LiF-BeF2-ZrF4-UF4 of the Molten Salt Reactor Experiment (about 64-30-5-1 mol %), in kg/m3:</p>
<p><code>d = 2575 - 0.513*t</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Only for the liquid, above 434 &deg;C. Estimated precision 1 % [Compere1975, Table 2.1].</li>
</ul>
<h4>References</h4>
<p>[Compere1975] Compere, E. L. et al. <i>Fission Product Behavior in the Molten Salt Reactor Experiment</i>. ORNL-4865, 1975.</p>
</html>"));
end d_T;
