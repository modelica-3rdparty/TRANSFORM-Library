within TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A;
function d_T "Density of DOWTHERM A"
  // Note: linear fit from 15 - 300 C, not over full range of source data
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d := -8.91977e-1*T + 1.32610e03;
  annotation (Documentation(info="<html>
<p>Density of liquid DOWTHERM A, a mixture of diphenyl oxide and biphenyl, in kg/m3:</p>
<p><code>d = 1326.10 - 0.891977*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Straight line through the table of the supplier from 15 to 300 &deg;C, within about 1 % of it. Above, the density falls faster: the line is 3 % high at 355 &deg;C and 7 % high at 405 &deg;C [Dow].</li>
<li>The effect of pressure is not included.</li>
</ul>
<h4>References</h4>
<p>[Dow] Dow Chemical Company. <i>DOWTHERM A Heat Transfer Fluid</i>. Technical data sheet, form 176-01472.</p>
</html>"));
end d_T;
