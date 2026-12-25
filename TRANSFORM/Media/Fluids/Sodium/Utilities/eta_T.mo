within TRANSFORM.Media.Fluids.Sodium.Utilities;
function eta_T "Dynamic viscosity of liquid sodium"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
algorithm
  eta:=7.9419e-5*exp(822.5/T);//-3.0655e-7*state.T+5.2303e-4
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of liquid sodium, in Pa.s:</p>
<p><code>eta = 7.9419e-5*exp(822.5/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>The origin of the coefficients is not known. Within 3 % of [Fink1995] from 500 to 1200 K.</li>
</ul>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
</html>"));
end eta_T;
