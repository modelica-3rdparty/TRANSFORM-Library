within TRANSFORM.Media.Fluids.FLiBe.Utilities_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
function cp_T "Specific heat capacity of the salt LiF-BeF2-ZrF4-UF4"
  import TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK.from_cal_gK;
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=from_cal_gK(0.57);
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the fuel salt LiF-BeF2-ZrF4-UF4 of the Molten Salt Reactor Experiment (about 64-30-5-1 mol %), in J/(kg.K):</p>
<p><code>cp = 0.57 cal/(g.K) = 2386</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives no change with temperature.</li>
<li>Only for the liquid, above 434 &deg;C. Estimated precision 3 % [Compere1975, Table 2.1].</li>
</ul>
<h4>References</h4>
<p>[Compere1975] Compere, E. L. et al. <i>Fission Product Behavior in the Molten Salt Reactor Experiment</i>. ORNL-4865, 1975.</p>
</html>"));
end cp_T;
