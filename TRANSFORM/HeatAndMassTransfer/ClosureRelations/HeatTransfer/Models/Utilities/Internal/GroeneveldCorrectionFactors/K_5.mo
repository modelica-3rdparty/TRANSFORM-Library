within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_5 "Axial flux distribution factor"
  input SI.HeatFlux q_BLA "Boiling length average heat flux";
  input SI.HeatFlux q_local "Local heat flux";
  input SItf.NonDim x_abs "Absolute quality";
  output Real K "Correction factor";
algorithm
  if x_abs > 0 then
    K := q_local/q_BLA;
  else
    K := 1;
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table for a heat flux that changes along the channel [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = q_local/q_BLA      for x_abs &gt; 0
K = 1                  otherwise</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>q_BLA</code> is the average heat flux from the point where the water reaches saturation to the point of interest.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_5;
