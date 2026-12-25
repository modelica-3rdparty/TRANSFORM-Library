within TRANSFORM.Media.Fluids.FLiBe.Utilities_9999Li7;
function eta_T "Dynamic viscosity of the salt LiF-BeF2 with 99.99 % lithium-7"
  import TRANSFORM.Units.Conversions.Functions.Temperature_K.to_degR;
  import from_lb_hrfeet =
    TRANSFORM.Units.Conversions.Functions.DynamicViscosity_kg_ms.from_lb_hrft;
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=from_lb_hrfeet(0.2806*exp(6759/to_degR(T)));
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the coolant salt LiF-BeF2 (66-34 mol %) with lithium that is 99.99 % lithium-7, in Pa.s, from an equation in the units of the source:</p>
<p><code>eta = 0.2806*exp(6759/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>T</code> in degrees Rankine and <code>eta</code> in lb/(ft.h), as in the source [Bettis1972, Table 3]. The function converts from K and to Pa.s.</li>
<li>The source gives no temperature range. Only for the liquid.</li>
</ul>
<h4>References</h4>
<p>[Bettis1972] Bettis, E. S., Alexander, L. G. and Watts, H. L. <i>Design Studies of a Molten-Salt Reactor Demonstration Plant</i>. ORNL-TM-3832, 1972.</p>
</html>"));
end eta_T;
