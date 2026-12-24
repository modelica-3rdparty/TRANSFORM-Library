within TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water;
function cp_T "Specific heat capacity of ethylene glycol with 50 % water"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp :=(7.3219e-4*(T-273.15) + 0.81485)*4180;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of a mixture of ethylene glycol and water, in J/(kg.K):</p>
<p><code>cp = 4180*(7.3219e-4*t + 0.81485)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius, for 50 % glycol by mass [MEGlobal, Fig. 8].</li>
<li>Pure glycol and water, without inhibitors. For its inhibited fluid with 50 % glycol by volume, [Dow2008] gives values 5 to 6 % lower from 10 to 40 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[MEGlobal] MEGlobal. <i>Ethylene Glycol Product Guide</i>.</p>
<p>[Dow2008] Dow Chemical Company. <i>Engineering and Operating Guide for DOWTHERM SR-1 and DOWTHERM 4000 Inhibited Ethylene Glycol-based Heat Transfer Fluids</i>. Form 180-01190, 2008.</p>
</html>"));
end cp_T;
