within TRANSFORM.Media.Fluids.FLiBe.Utilities_12Th_05U;
function d_T "Density of the salt LiF-BeF2-ThF4-UF4"
  import TRANSFORM.Units.Conversions.Functions.Temperature_K.to_degF;
  import from_lb_feet3 =
         TRANSFORM.Units.Conversions.Functions.Density_kg_m3.from_lb_ft3;
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:= from_lb_feet3(236.3-0.0233*to_degF(T));
  annotation (Documentation(info="<html>
<p>Density of the fuel salt LiF-BeF2-ThF4-UF4 (71.5-16-12-0.5 mol %), in kg/m3, from an equation in the units of the source:</p>
<p><code>d = 236.3 - 0.0233*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>T</code> in degrees Fahrenheit and <code>d</code> in lb/ft3, as in the source [Bettis1972, Table 3]. The function converts from K and to kg/m3.</li>
<li>The source gives no temperature range. Only for the liquid.</li>
</ul>
<h4>References</h4>
<p>[Bettis1972] Bettis, E. S., Alexander, L. G. and Watts, H. L. <i>Design Studies of a Molten-Salt Reactor Demonstration Plant</i>. ORNL-TM-3832, 1972.</p>
</html>"));
end d_T;
