within TRANSFORM.Media.Fluids.NaK.Utilities_22_78;
function lambda_T "Thermal conductivity of the sodium-potassium alloy NaK"
  import from_btu_hrfeetF =
    TRANSFORM.Units.Conversions.Functions.ThermalConductivity_W_mK.from_btu_hrftdegF;
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=15.0006 + 30.2877e-3*T-20.8095e-6*T^2;
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the liquid alloy of 22 % sodium and 78 % potassium by mass, in W/(m.K):</p>
<p><code>lambda = 15.0006 + 30.2877e-3*T - 20.8095e-6*T^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The equation of the source, given for 273 to 1573 K [IAEA2008, Eq. 3.52 and Table 3.20].</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end lambda_T;
