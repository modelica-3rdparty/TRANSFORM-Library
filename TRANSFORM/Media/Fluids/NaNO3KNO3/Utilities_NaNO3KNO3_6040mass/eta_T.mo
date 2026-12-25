within TRANSFORM.Media.Fluids.NaNO3KNO3.Utilities_NaNO3KNO3_6040mass;
function eta_T "Dynamic viscosity of the salt NaNO3-KNO3"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  // https://www.osti.gov/servlets/purl/786629/ Section 1.6.3
  //eta:=1e-3*(22.714-0.120*(T-273.15)+2.281e-4*(T-273.15)^2-1.474e-7*(T-273.15)^3);
  eta:=1.21e-4*exp(1841/T); // Derived from fitting polynomial equation. Has 4% average error over range 300-600°C as compared to polynomial form.
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt of 60 % NaNO3 and 40 % KNO3 by mass (solar salt), in Pa.s:</p>
<p><code>eta = 1.21e-4*exp(1841/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit of the polynomial of the source for 300 to 600 &deg;C. It is 8 % lower than that at 300 &deg;C and up to 6 % higher near 420 &deg;C [Zavoico2001, Section 1.6.3].</li>
</ul>
<h4>References</h4>
<p>[Zavoico2001] Zavoico, A. B. <i>Solar Power Tower Design Basis Document</i>. SAND2001-2100, 2001.</p>
</html>"));
end eta_T;
