within TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33;
function d_T "Density of the salt KCl-MgCl2"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
algorithm
  d:=2000.7-0.45709*T;
  annotation (Documentation(info="<html>
<p>Density of the salt KCl-MgCl2 (67-33 mol %), in kg/m3:</p>
<p><code>d = 2000.7 - 0.45709*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>For 1030 to 1140 K, with an uncertainty of 1.5 % [Sohal2010].</li>
</ul>
<h4>References</h4>
<p>[Sohal2010] Sohal, M. S. et al. <i>Engineering Database of Liquid Salt Thermophysical and Thermochemical Properties</i>. INL/EXT-10-18297, 2010.</p>
</html>"));
end d_T;
