within TRANSFORM.Media.Fluids.Water.Utilities_WaterHot;
function cp_T "Specific heat capacity of hot water at 15.5 MPa"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
protected
  Real c[:] = {4.1075749617613013, -5650.8665560981999, 8.7313628135952666, 4.1931010264902353};
  Integer nC = size(c,1);
algorithm
    cp :=(c[1]*exp(c[2]/T+c[3]) + c[4])*1e3;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of hot liquid water at a pressure of 15.5 MPa, in J/(kg.K):</p>
<p><code>cp = 1000*(4.1075750*exp(8.7313628 - 5650.86656/T) + 4.1931010)</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Fit for liquid water at 15.5 MPa from 300 to 600 K. Within 1.5 % of [IAPWS-IF97] up to 590 K, and 4 % low at 600 K.</li>
<li>Near the saturation temperature of 618 K the heat capacity rises much faster than the fit.</li>
<li>Use a water medium of the Modelica Standard Library where more accuracy is needed.</li>
</ul>
<h4>References</h4>
<p>[IAPWS-IF97] <i>Revised Release on the IAPWS Industrial Formulation 1997 for the Thermodynamic Properties of Water and Steam</i>.</p>
</html>"));
end cp_T;
