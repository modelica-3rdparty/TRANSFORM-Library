within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_1 "Diameter effect factor"
  input SI.Length D_hyd "Hydraulic diameter of subchannel";
  output Real K "Correction factor";
algorithm
  if D_hyd < 0.002 then
    K := 1;
  elseif D_hyd > 0.025 then
    K := 0.57;
  else
    K := sqrt(0.008/D_hyd);
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table, which is for a tube of 8 mm, for another hydraulic diameter [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = sqrt(0.008/D_hyd)      for 0.002 &lt;= D_hyd &lt;= 0.025, in m
K = 0.57                   for D_hyd &gt; 0.025</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The source gives nothing below 2 mm. There the factor is set to 1, half of its value just above 2 mm, so do not use it for such narrow channels.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_1;
