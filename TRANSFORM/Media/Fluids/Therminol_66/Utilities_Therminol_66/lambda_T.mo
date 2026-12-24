within TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66;
function lambda_T "Thermal conductivity of Therminol 66"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda :=-0.000033*(T-273.15) - 0.00000015*((T-273.15)^2) + 0.118294;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of liquid Therminol 66, in W/(m.K):</p>
<p><code>lambda = 0.118294 - 3.3e-5*t - 1.5e-7*t^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Equation of the supplier [Solutia1998]. It agrees with the table there within 1 % from 0 to 380 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Solutia1998] Solutia. <i>Therminol 66: High Performance Highly Stable Heat Transfer Fluid</i>. 1998.</p>
</html>"));
end lambda_T;
