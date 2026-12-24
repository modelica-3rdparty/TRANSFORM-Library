within TRANSFORM.Media.Fluids.NaClKClMgCl2.Utilities_30_20_50;
function lambda_T "Thermal conductivity of the salt NaCl-KCl-MgCl2"
  input SI.Temperature T "Temperature";
  input Integer option=1 "Source of the data, 1 or 2";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  if option == 1 then
    lambda:=0.39;
  elseif option == 2 then
    lambda := 7.151e-7*(T-273.15)^2-1.066e-3*(T-273.15)+0.811;
  else
    assert(true, "lambda error");
  end if;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the salt NaCl-KCl-MgCl2 (30-20-50 mol %), from two sources, in W/(m.K):</p>
<pre>option 1: lambda = 0.39
option 2: lambda = 7.151e-7*t^2 - 1.066e-3*t + 0.811</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>t</code> is the temperature in degrees Celsius.</li>
<li>Option 1 is a constant that is taken from [Petroski2009]. It was not compared with that paper.</li>
<li>Option 2 is for 450 to 700 &deg;C [Zhao2020, Table 12].</li>
<li>Option 2 was measured with 21.6-40.9-37.5 mol %, which is not the composition of option 1 [Zhao2020, Table 9].</li>
<li><code>option</code> selects the source, 1 or 2. There is no message for another number, and the result is then undefined.</li>
</ul>
<h4>References</h4>
<p>[Petroski2009] Petroski, R., Hejzlar, P. and Todreas, N. E. Thermal hydraulic design of a liquid salt-cooled flexible conversion ratio fast reactor. <i>Nuclear Engineering and Design</i> 239 (2009), 2612-2625.</p>
<p>[Zhao2020] Zhao, Y. <i>Molten Chloride Thermophysical Properties, Chemical Optimization, and Purification</i>. NREL/TP-5500-78047, 2020.</p>
</html>"));
end lambda_T;
