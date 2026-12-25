within TRANSFORM.Media.Fluids.Sodium.Utilities;
function lambda_T "Thermal conductivity of liquid sodium"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=-0.043096*T + 99.3504;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of liquid sodium, in W/(m.K):</p>
<p><code>lambda = 99.3504 - 0.043096*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The origin of the coefficients is not known. Within 4 % of [Fink1995] from 500 to 1200 K. At 400 K it is 6 % low.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end lambda_T;
