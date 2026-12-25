within TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A;
function cp_T "Specific heat capacity of DOWTHERM A"
  // Note: linear fit from 15 - 300 C, not over full range of source data
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp := 2.79813*T + 7.54676e2;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of liquid DOWTHERM A, a mixture of diphenyl oxide and biphenyl, in J/(kg.K):</p>
<p><code>cp = 2.79813*T + 754.676</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Straight line through the table of the supplier from 15 to 300 &deg;C, within 0.3 % of it. At 400 &deg;C it is 3 % low [Dow].</li>
</ul>
<h4>References</h4>
<p>[Dow] Dow Chemical Company. <i>DOWTHERM A Heat Transfer Fluid</i>. Technical data sheet, form 176-01472.</p>
</html>"));
end cp_T;
