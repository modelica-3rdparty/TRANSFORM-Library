within TRANSFORM.Media.Fluids.FLiBe.Utilities_9999Li7;
function lambda_T "Thermal conductivity of the salt LiF-BeF2 with 99.99 % lithium-7"
  import from_btu_hrfeetF =
    TRANSFORM.Units.Conversions.Functions.ThermalConductivity_W_mK.from_btu_hrftdegF;
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
algorithm
  lambda:=from_btu_hrfeetF(0.58);
  annotation (Documentation(info="<html>
<p>Thermal conductivity of the coolant salt LiF-BeF2 (66-34 mol %) with lithium that is 99.99 % lithium-7, in W/(m.K):</p>
<p><code>lambda = 0.58 Btu/(h.ft.degF) = 1.00</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives no change with temperature. From [Bettis1972, Table 3].</li>
</ul>
<h4>References</h4>
<p>[Bettis1972] Bettis, E. S., Alexander, L. G. and Watts, H. L. <i>Design Studies of a Molten-Salt Reactor Demonstration Plant</i>. ORNL-TM-3832, 1972.</p>
</html>"));
end lambda_T;
