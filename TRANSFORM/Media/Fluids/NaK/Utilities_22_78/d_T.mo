within TRANSFORM.Media.Fluids.NaK.Utilities_22_78;
function d_T "Density of the sodium-potassium alloy NaK"
  import TRANSFORM.Units.Conversions.Functions.Temperature_K.to_degF;
  import from_lb_feet3 =
         TRANSFORM.Units.Conversions.Functions.Density_kg_m3.from_lb_ft3;
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:= 933.68 - 0.2424*T;
  annotation (Documentation(info="<html>
<p>Density of the liquid alloy of 22 % sodium and 78 % potassium by mass, in kg/m3:</p>
<p><code>d = 933.68 - 0.2424*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 0.5 % of the table of the source from 273 to 1273 K [IAEA2008, Table 3.20].</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end d_T;
