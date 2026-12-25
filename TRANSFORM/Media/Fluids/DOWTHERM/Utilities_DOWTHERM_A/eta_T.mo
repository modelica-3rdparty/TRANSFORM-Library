within TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A;
function eta_T "Dynamic viscosity of DOWTHERM A"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta := 4.31224E-06*exp(2021.208061/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of liquid DOWTHERM A, a mixture of diphenyl oxide and biphenyl, in Pa.s:</p>
<p><code>eta = 4.31224e-6*exp(2021.208061/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 10 % of the table of the supplier from 15 to 140 &deg;C [Dow].</li>
<li>Above, it is too low: by 22 % at 205 &deg;C and by about 30 % from 300 to 400 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Dow] Dow Chemical Company. <i>DOWTHERM A Heat Transfer Fluid</i>. Technical data sheet, form 176-01472.</p>
</html>"));
end eta_T;
