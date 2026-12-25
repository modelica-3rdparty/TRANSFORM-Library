within TRANSFORM.Media.Fluids.DOWTHERM.Utilities_DOWTHERM_A;
function lambda_T "Thermal conductivity of DOWTHERM A"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda := 1.85606E-01 - 1.60002E-04*T;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of liquid DOWTHERM A, a mixture of diphenyl oxide and biphenyl, in W/(m.K):</p>
<p><code>lambda = 0.185606 - 1.60002e-4*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Agrees with the table of the supplier from 15 to 405 &deg;C [Dow].</li>
</ul>
<h4>References</h4>
<p>[Dow] Dow Chemical Company. <i>DOWTHERM A Heat Transfer Fluid</i>. Technical data sheet, form 176-01472.</p>
</html>"));
end lambda_T;
