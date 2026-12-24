within TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66;
function vaporPressure_T "Vapor pressure of Therminol 66"
  input SI.Temperature T "Temperature";
  output SI.Pressure psat "Vapor pressure";
algorithm
  psat :=exp(-9094.51/((T-273.15)+340) + 17.6371)*1e3;
  annotation (Documentation(info="<html>
<p>Vapor pressure of Therminol 66, in Pa:</p>
<p><code>psat = 1000*exp(17.6371 - 9094.51/(t + 340))</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Equation of the supplier [Solutia1998]. It agrees with the table there within 1 % from 150 to 380 &deg;C. From 70 to 140 &deg;C, where the table has one or two digits, the difference is up to 10 %.</li>
</ul>
<h4>References</h4>
<p>[Solutia1998] Solutia. <i>Therminol 66: High Performance Highly Stable Heat Transfer Fluid</i>. 1998.</p>
</html>"));
end vaporPressure_T;
