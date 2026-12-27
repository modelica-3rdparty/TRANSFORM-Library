within TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A;
function eta_T "Dynamic viscosity of DOWTHERM A"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta := exp(-14.68391 + (6117.467 + (-1.954432e6 + 2.797788e8/T)/T)/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of liquid DOWTHERM A, a mixture of diphenyl oxide and biphenyl, in Pa.s:</p>
<p><code>eta = exp(-14.68391 + 6117.467/T - 1.954432e6/T^2 + 2.797788e8/T^3)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 3 % of the table of the supplier from 15 to 405 &deg;C [Dow].</li>
</ul>
<h4>References</h4>
<p>[Dow] Dow Chemical Company. <i>DOWTHERM A Heat Transfer Fluid</i>. Technical data sheet, form 176-01472.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/DOWTHERM/Utilities_DOWTHERM_A/eta_T.html\">Heat transfer oils, glycol and engine oil</a> (web page).</p>
</html>"));
end eta_T;
