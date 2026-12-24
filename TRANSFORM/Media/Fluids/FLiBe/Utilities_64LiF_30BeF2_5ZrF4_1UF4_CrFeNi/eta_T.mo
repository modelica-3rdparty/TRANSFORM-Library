within TRANSFORM.Media.Fluids.FLiBe.Utilities_64LiF_30BeF2_5ZrF4_1UF4_CrFeNi;
function eta_T "Dynamic viscosity of the salt LiF-BeF2-ZrF4-UF4"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=0.116e-3*exp(3755/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the fuel salt LiF-BeF2-ZrF4-UF4 of the Molten Salt Reactor Experiment (about 64-30-5-1 mol %), in Pa.s:</p>
<p><code>eta = 1.16e-4*exp(3755/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Only for the liquid, above 434 &deg;C. Estimated precision 7 % [Compere1975, Table 2.1].</li>
</ul>
<h4>References</h4>
<p>[Compere1975] Compere, E. L. et al. <i>Fission Product Behavior in the Molten Salt Reactor Experiment</i>. ORNL-4865, 1975.</p>
</html>"));
end eta_T;
