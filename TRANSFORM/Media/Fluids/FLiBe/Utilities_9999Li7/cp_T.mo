within TRANSFORM.Media.Fluids.FLiBe.Utilities_9999Li7;
function cp_T "Specific heat capacity of the salt LiF-BeF2 with 99.99 % lithium-7"
  import from_btu_lbF =
    TRANSFORM.Units.Conversions.Functions.SpecificHeatAndEntropy_J_kgK.from_btu_lbdegF;
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=from_btu_lbF(0.57);
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the coolant salt LiF-BeF2 (66-34 mol %) with lithium that is 99.99 % lithium-7, in J/(kg.K):</p>
<p><code>cp = 0.57 Btu/(lb.degF) = 2386</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives no change with temperature. From [Bettis1972, Table 3].</li>
</ul>
<h4>References</h4>
<p>[Bettis1972] Bettis, E. S., Alexander, L. G. and Watts, H. L. <i>Design Studies of a Molten-Salt Reactor Demonstration Plant</i>. ORNL-TM-3832, 1972.</p>
</html>"));
end cp_T;
