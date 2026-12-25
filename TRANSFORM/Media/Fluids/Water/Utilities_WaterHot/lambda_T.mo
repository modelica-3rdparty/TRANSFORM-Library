within TRANSFORM.Media.Fluids.Water.Utilities_WaterHot;
function lambda_T "Thermal conductivity of hot water at 15.5 MPa"
  input SI.Temperature T "Temperature";
  output SI.ThermalConductivity lambda "Thermal conductivity";
protected
  Real c[:] = {-5.07469277e-06,4.20288013e-03,-1.78694789e-01};
  Integer nC = size(c,1);
algorithm
    lambda :=sum({c[i]*T^(nC - i) for i in 1:nC});
  annotation (Documentation(info="<html>
<p>Thermal conductivity of hot liquid water at a pressure of 15.5 MPa, in W/(m.K):</p>
<p><code>lambda = -0.178694789 + 4.20288013e-3*T - 5.07469277e-6*T^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit for liquid water at 15.5 MPa from 300 to 600 K. Within 1.5 % of the international standard [IAPWS2011].</li>
</ul>
<h4>References</h4>
<p>[IAPWS2011] <i>Release on the IAPWS Formulation 2011 for the Thermal Conductivity of Ordinary Water Substance</i>.</p>
</html>"));
end lambda_T;
