within TRANSFORM.Media.Fluids.Sodium.Utilities;
function cp_T "Specific heat capacity of liquid sodium"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=7.4338e-3*T+1.287e3;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of liquid sodium, in J/(kg.K):</p>
<p><code>cp = 1287 + 7.4338e-3*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The origin of the coefficients is not known. Within 3.5 % of [Fink1995] from 500 to 1200 K. There the heat capacity has a minimum near 1000 K, which a straight line cannot follow; at 400 K the line is 6 % low.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end cp_T;
