within TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass;
function cp_T "Specific heat capacity of the salt NaNO3-KNO3"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  // https://www.osti.gov/servlets/purl/786629/ Section 1.6.3
  cp:=1443+0.172*(T-273.15);
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt of 60 % NaNO3 and 40 % KNO3 by mass (solar salt), in J/(kg.K):</p>
<p><code>cp = 1443 + 0.172*t</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>For 300 to 600 &deg;C [Zavoico2001, Section 1.6.3].</li>
</ul>
<h4>References</h4>
<p>[Zavoico2001] Zavoico, A. B. <i>Solar Power Tower Design Basis Document</i>. SAND2001-2100, 2001.</p>
</html>"));
end cp_T;
