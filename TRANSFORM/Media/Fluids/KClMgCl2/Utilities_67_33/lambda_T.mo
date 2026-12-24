within TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33;
function lambda_T "Thermal conductivity of the salt KCl-MgCl2"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=0.2469 + 5.025e-4*T;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt KCl-MgCl2 (67-33 mol %), in W/(m.K):</p>
<p><code>lambda = 0.2469 + 5.025e-4*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>For 730 to 760 K only, with an uncertainty of 20 % [Sohal2010].</li>
<li>Above, it is likely to be too high: at 1073 K it gives 0.79 W/(m.K), where [Williams2006b, Table 5] estimates 0.39.</li>
</ul>
<h4>References</h4>
<p>[Sohal2010] Sohal, M. S. et al. <i>Engineering Database of Liquid Salt Thermophysical and Thermochemical Properties</i>. INL/EXT-10-18297, 2010.</p>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end lambda_T;
