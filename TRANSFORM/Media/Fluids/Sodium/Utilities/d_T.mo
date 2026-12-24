within TRANSFORM.Media.Fluids.Sodium.Utilities;
function d_T "Density of liquid sodium"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:=-0.24093*T+1.0196e3;
  annotation (Documentation(info="<html>
<p>Density of liquid sodium, in kg/m3:</p>
<p><code>d = 1019.6 - 0.24093*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The origin of the coefficients is not known. Within 0.3 % of [Fink1995] from 500 to 1200 K.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end d_T;
