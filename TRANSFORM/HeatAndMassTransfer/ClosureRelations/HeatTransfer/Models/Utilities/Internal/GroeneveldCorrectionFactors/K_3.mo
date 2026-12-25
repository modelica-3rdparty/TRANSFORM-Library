within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_3 "Mid-plane spacer factor"
  input SI.Length D_hyd "Hydraulic diameter of subchannel";
  input SItf.MassFlux G "Mass flux";
  input SItf.NonDim K_g "Pressure loss coefficient of spacer";
  input SI.Length L_sp "Distance to the mid-plane of the spacer upstream";
  output Real K "Correction factor";
protected
  Real A;
  Real B;
algorithm
  A := 1.5*sqrt(K_g)*(abs(G)/1000)^(0.2);
  B := 0.10;
  K := 1 + A*exp(-B*L_sp/D_hyd);
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table for the spacers of a rod bundle, which raise it downstream of each spacer [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = 1 + A*exp(-0.1*L_sp/D_hyd)
A = 1.5*sqrt(K_g)*(abs(G)/1000)^0.2</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>L_sp</code> is the distance from the spacer upstream to the point of interest, not the distance between two spacers. The factor is largest at the spacer and falls along the flow.</li>
<li><code>G</code> is in kg/(m2.s).</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_3;
