within TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass;
function d_T "Density of the salt NaNO3-KNO3"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  // https://www.osti.gov/servlets/purl/786629/ Section 1.6.3
  d:=-0.636*(T-273.15)+2090;
  annotation (Documentation(info="<html>
<p>Density of the salt of 60 % NaNO3 and 40 % KNO3 by mass (solar salt), in kg/m3:</p>
<p><code>d = 2090 - 0.636*t</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>For 300 to 600 &deg;C [Zavoico2001, Section 1.6.3].</li>
</ul>
<h4>References</h4>
<p>[Zavoico2001] Zavoico, A. B. <i>Solar Power Tower Design Basis Document</i>. SAND2001-2100, 2001.</p>
</html>"));
end d_T;
