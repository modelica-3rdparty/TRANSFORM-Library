within TRANSFORM.Media.Fluids.Water.Utilities_WaterHot;
function d_T "Density of hot water at 15.5 MPa"
  input SI.Temperature T "Temperature";
  output SI.Density d "Density";
protected
  Real c[:] = {-1.07607146e+00,1.36429971e+03};
  Integer nC = size(c,1);
algorithm
    d :=sum({c[i]*T^(nC - i) for i in 1:nC});
  annotation (Documentation(info="<html>
<p>Density of hot liquid water at a pressure of 15.5 MPa, in kg/m3:</p>
<p><code>d = 1364.29971 - 1.07607146*T</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit for liquid water at 15.5 MPa from 300 to 600 K. Within 2.5 % of [IAPWS-IF97] from 340 to 560 K. It is 4 % high at 300 K and 9 % high at 600 K, because the density does not fall along a straight line.</li>
<li>Use a water medium of the Modelica Standard Library where more accuracy is needed.</li>
</ul>
<h4>References</h4>
<p>[IAPWS-IF97] <i>Revised Release on the IAPWS Industrial Formulation 1997 for the Thermodynamic Properties of Water and Steam</i>.</p>
</html>"));
end d_T;
