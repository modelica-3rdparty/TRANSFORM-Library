within TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass;
function lambda_T "Thermal conductivity of the salt NaNO3-KNO3"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  // https://www.osti.gov/servlets/purl/786629/ Section 1.6.3
  lambda:=1.9e-4*(T-273.15) + 0.443;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt of 60 % NaNO3 and 40 % KNO3 by mass (solar salt), in W/(m.K):</p>
<p><code>lambda = 0.443 + 1.9e-4*t</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>For 300 to 600 &deg;C [Zavoico2001, Section 1.6.3].</li>
</ul>
<h4>References</h4>
<p>[Zavoico2001] Zavoico, A. B. <i>Solar Power Tower Design Basis Document</i>. SAND2001-2100, 2001.</p>
</html>"));
end lambda_T;
