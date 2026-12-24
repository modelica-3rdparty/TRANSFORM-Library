within TRANSFORM.Media.Fluids.FLiBe.Utilities_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
function lambda_T "Thermal conductivity of the salt LiF-BeF2-ZrF4-UF4"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=1.0;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the fuel salt LiF-BeF2-ZrF4-UF4 of the Molten Salt Reactor Experiment (about 64-30-5-1 mol %), in W/(m.K):</p>
<p><code>lambda = 1</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives no change with temperature.</li>
<li>Only for the liquid, above 434 &deg;C. Estimated precision 10 % [Compere1975, Table 2.1].</li>
</ul>
<h4>References</h4>
<p>[Compere1975] Compere, E. L. et al. <i>Fission Product Behavior in the Molten Salt Reactor Experiment</i>. ORNL-4865, 1975.</p>
</html>"));
end lambda_T;
