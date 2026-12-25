within TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water;
function d_T "Density of ethylene glycol with 50 % water"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d :=-0.002435*(T-273.15)^2.0 - 0.338484*(T-273.15) + 1082.287;
  annotation (Documentation(info="<html>
<p>Density of a mixture of ethylene glycol and water, in kg/m3:</p>
<p><code>d = 1082.287 - 0.338484*t - 0.002435*t^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Fit of the table for a fluid with inhibitors and 50 % glycol by volume from -30 to 120 &deg;C, within 0.1 % [Dow2008].</li>
<li>By volume, not by mass: the heat capacity, the viscosity and the conductivity in this package are for 50 % glycol by mass.</li>
</ul>
<h4>References</h4>
<p>[Dow2008] Dow Chemical Company. <i>Engineering and Operating Guide for DOWTHERM SR-1 and DOWTHERM 4000 Inhibited Ethylene Glycol-based Heat Transfer Fluids</i>. Form 180-01190, 2008.</p>
</html>"));
end d_T;
