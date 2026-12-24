within TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66;
function eta_T "Dynamic viscosity of Therminol 66"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta :=d_T(T)*exp((586.375/((T-273.15) + 62.5)) - 2.2809)*1e-6;
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of liquid Therminol 66, in Pa.s:</p>
<p><code>eta = 1e-6*d*exp(586.375/(t + 62.5) - 2.2809)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius and <code>d</code> is the density from <a href=\"modelica://TRANSFORM.Media.Fluids.Therminol_66.Utilities_Therminol_66.d_T\">d_T</a>. The exponential function is the kinematic viscosity in mm2/s.</li>
<li>Equation of the supplier [Solutia1998]. It agrees with the table there within 5 % from 30 to 345 &deg;C and 7 % at 0 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Solutia1998] Solutia. <i>Therminol 66: High Performance Highly Stable Heat Transfer Fluid</i>. 1998.</p>
</html>"));
end eta_T;
