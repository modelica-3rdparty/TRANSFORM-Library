within TRANSFORM.Media.Fluids.NaClKClMgCl2.Utilities_30_20_50;
function d_T "Density of the salt NaCl-KCl-MgCl2"
  input SI.Temperature T "Temperature";
  input Integer option= 1 "Source of the data, 1 or 2";
  output SI.Density d "Density";
algorithm
  if option == 1 then
  d:= 2226 - 0.778*(T-273.15);
  elseif option == 2 then
  d:= 1974-0.5878*(T-273.15);
  else
    assert(true,"d error");
  end if;
  annotation (Documentation(info="<html>
<p>Density of the salt NaCl-KCl-MgCl2 (30-20-50 mol %), from two sources, in kg/m3:</p>
<pre>option 1: d = 2226 - 0.778*t
option 2: d = 1974 - 0.5878*t</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Option 1 is for 420 to 610 &deg;C [Raseman1960], option 2 for 450 to 700 &deg;C [Zhao2020, Table 12].</li>
<li>Option 2 was measured with 21.6-40.9-37.5 mol %, which is not the composition of option 1 [Zhao2020, Table 9].</li>
<li><code>option</code> selects the source, 1 or 2. There is no message for another number, and the result is then undefined.</li>
</ul>
<h4>References</h4>
<p>[Raseman1960] Raseman, C. J. et al. <i>Engineering Experience at Brookhaven National Laboratory in Handling Fused Chloride Salts</i>. BNL-627, 1960.</p>
<p>[Zhao2020] Zhao, Y. <i>Molten Chloride Thermophysical Properties, Chemical Optimization, and Purification</i>. NREL/TP-5500-78047, 2020.</p>
</html>"));
end d_T;
