within TRANSFORM.Media.Fluids.NaK.Utilities_22_78;
function cp_T "Specific heat capacity of the sodium-potassium alloy NaK"
  import from_btu_lbF =
    TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK.from_btu_lbdegF;
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=3.884e-4*T^2 - 0.60967*T+1109.9;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the liquid alloy of 22 % sodium and 78 % potassium by mass, in J/(kg.K):</p>
<p><code>cp = 1109.9 - 0.60967*T + 3.884e-4*T^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 1.2 % of the table of the source from 273 to 1573 K [IAEA2008, Table 3.20].</li>
</ul>
<h4>References</h4>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end cp_T;
