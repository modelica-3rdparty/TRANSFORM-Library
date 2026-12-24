within TRANSFORM.Media.Fluids.NaK.Utilities_22_78;
function eta_T "Dynamic viscosity of the sodium-potassium alloy NaK"
  import TRANSFORM.Units.Conversions.Functions.Temperature_K.to_degR;
  import from_lb_hrfeet =
    TRANSFORM.Units.Conversions.Functions.DynamicViscosity_kg_ms.from_lb_hrft;
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=9.3083e-5*exp(556/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the liquid alloy of 22 % sodium and 78 % potassium by mass, in Pa.s:</p>
<p><code>eta = 9.3083e-5*exp(556/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 10 % of the table of the source from 283 to 783 K [IAEA2008, Table 3.20].</li>
<li>Above, it is too high: by 16 % at 973 K and by 30 % at 1200 K.</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end eta_T;
