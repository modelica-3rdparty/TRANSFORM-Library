within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_7 "Flow-orientation factor"
  input SI.Length D_hyd "Hydraulic diameter of subchannel";
  input SItf.NonDim f_L "Friction factor of the channel";
  input SItf.MassFlux G "Mass flux";
  input SI.Density rho_lsat "Fluid saturation density";
  input SI.Density rho_vsat "Vapor saturation density";
  input SItf.NonDim x_abs "Absolute quality";
  input SI.Acceleration g_n=Modelica.Constants.g_n "Gravity coefficient";
  output Real K "Correction factor";
protected
  Real alpha "Void fraction";
  Real r "(1 - x_abs)/(1 - alpha), written so that it has a value at x_abs = 1";
  Real T_1;
algorithm
  // This alpha should be changed to the correlation of Premoli et al. (1970)
  alpha := x_abs*rho_lsat/(x_abs*rho_lsat + (1 - x_abs)*rho_vsat);
  r := (x_abs*rho_lsat + (1 - x_abs)*rho_vsat)/rho_vsat;
  if alpha > 0 then
    T_1 := r^2*f_L*abs(G)^2/(g_n*D_hyd*rho_lsat*(rho_lsat - rho_vsat)*sqrt(alpha));
    K := 1 - exp(-sqrt(T_1/3));
  else
    // Without steam: limit of K for alpha -> 0
    T_1 := 0;
    K := 1;
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table, which is for vertical flow, for a horizontal channel: steam collects at the top when the flow is slow [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = 1 - exp(-sqrt(T_1/3))      for x_abs &gt; 0
K = 1                          for x_abs &lt;= 0
T_1 = ((1 - x_abs)/(1 - alpha))^2*f_L*G^2/(g_n*D_hyd*rho_lsat*(rho_lsat - rho_vsat)*sqrt(alpha))
alpha = x_abs*rho_lsat/(x_abs*rho_lsat + (1 - x_abs)*rho_vsat)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>alpha</code> is the void fraction of the homogeneous model. The source takes it from the correlation of Premoli et al.</li>
<li>Without steam the factor is 1, the limit for <code>alpha</code> going to zero. Without flow it is 0 as soon as there is steam.</li>
</ul>
<h4>Implementation</h4>
<p><code>(1 - x_abs)/(1 - alpha)</code> is written as <code>(x_abs*rho_lsat + (1 - x_abs)*rho_vsat)/rho_vsat</code>. It is the same number and has the value <code>rho_lsat/rho_vsat</code> at <code>x_abs = 1</code>, where the first form is 0/0.</p>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_7;
