within TRANSFORM.Media.Fluids.Water.Utilities_WaterHot;
function eta_T "Dynamic viscosity of hot water at 15.5 MPa"
  input SI.Temperature T "Temperature";
  output SI.DynamicViscosity eta "Dynamic viscosity";
protected
  Real c[:] = {5.5808071028313786e-06, 1489.2184879839522};
  Integer nC = size(c,1);
algorithm
    eta :=c[1]*exp(c[2]/T);
  annotation (Documentation(info="<html>
<p>Dynamic viscosity of hot liquid water at a pressure of 15.5 MPa, in Pa.s:</p>
<p><code>eta = 5.5808071e-6*exp(1489.21849/T)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit for liquid water at 15.5 MPa from 300 to 600 K. Up to 6 % higher than the international standard near 350 K, 6 % lower at 300 K, and 10 to 15 % lower from 500 to 600 K [IAPWS2008].</li>
<li>Use a water medium of the Modelica Standard Library where more accuracy is needed.</li>
</ul>
<h4>References</h4>
<p>[IAPWS2008] <i>Release on the IAPWS Formulation 2008 for the Viscosity of Ordinary Water Substance</i>.</p>
</html>"));
end eta_T;
