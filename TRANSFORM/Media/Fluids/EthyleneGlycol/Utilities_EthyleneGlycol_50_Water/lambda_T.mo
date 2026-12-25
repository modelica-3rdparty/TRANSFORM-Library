within TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water;
function lambda_T "Thermal conductivity of ethylene glycol with 50 % water"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda :=(8.9758*(1e-5)*(T-273.15) - 1.3975*(1e-6)*((T-273.15)^2) + 0.23951)*1.7295772056;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of a mixture of ethylene glycol and water, in W/(m.K):</p>
<p><code>lambda = 1.7295772*(0.23951 + 8.9758e-5*t - 1.3975e-6*t^2)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius, for 50 % glycol by mass [MEGlobal, Fig. 9].</li>
<li>Pure glycol and water, without inhibitors. For its inhibited fluid with 50 % glycol by volume, [Dow2008] gives 12 % less at 20 &deg;C and 2 % less at 100 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[MEGlobal] MEGlobal. <i>Ethylene Glycol Product Guide</i>.</p>
<p>[Dow2008] Dow Chemical Company. <i>Engineering and Operating Guide for DOWTHERM SR-1 and DOWTHERM 4000 Inhibited Ethylene Glycol-based Heat Transfer Fluids</i>. Form 180-01190, 2008.</p>
</html>"));
end lambda_T;
