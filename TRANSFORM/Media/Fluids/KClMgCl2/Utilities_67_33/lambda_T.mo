within TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33;
function lambda_T "Thermal conductivity of the salt KCl-MgCl2"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=0.40;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt KCl-MgCl2 (67-33 mol %), in W/(m.K):</p>
<p><code>lambda = 0.40</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>An estimate, not a measurement: the conductivity that [Williams2006b, Table 6] predicts for 700 &deg;C from the values of the pure salts.</li>
<li>A constant: the change with temperature is not known.</li>
<li>Only for the liquid.</li>
</ul>
<h4>References</h4>
<p>[Williams2006b] Williams, D. F. <i>Assessment of Candidate Molten Salt Coolants for the NGNP/NHI Heat-Transfer Loop</i>. ORNL/TM-2006/69, 2006.</p>
</html>"));
end lambda_T;
