within TRANSFORM.Media.Fluids.EthyleneGlycol.Utilities_EthyleneGlycol_50_Water;
function eta_T "Dynamic viscosity of ethylene glycol with 50 % water"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta :=1e-3*exp(-3.47509 + 691.856/(T - 148.398));
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of a mixture of ethylene glycol and water, in Pa.s:</p>
<p><code>eta = 0.001*exp(691.856/(T - 148.398) - 3.47509)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit of the data of the supplier for 50 % glycol by mass, within 0.7 % from -18 to 121 &deg;C [MEGlobal, Fig. 7].</li>
<li>Pure glycol and water, without inhibitors. For its inhibited fluid with 50 % glycol by volume, [Dow2008] gives values up to 10 % higher.</li>
</ul>
<h4>References</h4>
<p>[MEGlobal] MEGlobal. <i>Ethylene Glycol Product Guide</i>.</p>
<p>[Dow2008] Dow Chemical Company. <i>Engineering and Operating Guide for DOWTHERM SR-1 and DOWTHERM 4000 Inhibited Ethylene Glycol-based Heat Transfer Fluids</i>. Form 180-01190, 2008.</p>
</html>"));
end eta_T;
