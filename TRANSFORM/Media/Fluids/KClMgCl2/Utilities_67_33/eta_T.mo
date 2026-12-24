within TRANSFORM.Media.Fluids.KClMgCl2.Utilities_67_33;
function eta_T "Dynamic viscosity of the salt KCl-MgCl2"
  import TRANSFORM.Math.spliceTanh;
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=1.408e-4*exp(2262.979/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of the salt KCl-MgCl2 (67-33 mol %), in Pa.s:</p>
<p><code>eta = 1.408e-4*exp(2262.979/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>For 900 to 1030 K [Sohal2010].</li>
</ul>
<h4>References</h4>
<p>[Sohal2010] Sohal, M. S. et al. <i>Engineering Database of Liquid Salt Thermophysical and Thermochemical Properties</i>. INL/EXT-10-18297, 2010.</p>
</html>"));
end eta_T;
