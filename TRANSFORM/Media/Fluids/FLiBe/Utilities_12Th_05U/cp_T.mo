within TRANSFORM.Media.Fluids.FLiBe.Utilities_12Th_05U;
function cp_T "Specific heat capacity of the salt LiF-BeF2-ThF4-UF4"
  import from_btu_lbF =
    TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK.from_btu_lbdegF;
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=from_btu_lbF(0.32);
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the fuel salt LiF-BeF2-ThF4-UF4 (71.5-16-12-0.5 mol %), in J/(kg.K):</p>
<p><code>cp = 0.32 Btu/(lb.degF) = 1340</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives no change with temperature. From [Bettis1972, Table 3].</li>
</ul>
<h4>References</h4>
<p>[Bettis1972] Bettis, E. S., Alexander, L. G. and Watts, H. L. <i>Design Studies of a Molten-Salt Reactor Demonstration Plant</i>. ORNL-TM-3832, 1972.</p>
</html>"));
end cp_T;
