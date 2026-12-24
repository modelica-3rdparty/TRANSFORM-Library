within TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33;
function cp_T "Specific heat capacity of the salt KCl-MgCl2"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  cp:=1150;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt KCl-MgCl2 (67-33 mol %), in J/(kg.K):</p>
<p><code>cp = 1150</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant: the source gives a single value [Sohal2010].</li>
<li>Only for the liquid.</li>
</ul>
<h4>References</h4>
<p>[Sohal2010] Sohal, M. S. et al. <i>Engineering Database of Liquid Salt Thermophysical and Thermochemical Properties</i>. INL/EXT-10-18297, 2010.</p>
</html>"));
end cp_T;
