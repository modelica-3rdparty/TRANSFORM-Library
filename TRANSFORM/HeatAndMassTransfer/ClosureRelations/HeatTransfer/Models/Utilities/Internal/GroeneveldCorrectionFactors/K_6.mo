within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_6
  "Radial/circumferential (R/C) flux distribution factor"
  input SI.HeatFlux q_rc_avg "Average R/C flux at a height z";
  input SI.HeatFlux q_rc_max "Maximum R/C flux at a height z";
  input SItf.NonDim x_abs "Absolute quality";
  output Real K "Correction factor";
algorithm
  if x_abs > 0 then
    K := q_rc_avg/q_rc_max;
  else
    K := 1;
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table for a heat flux that changes around the rod or across the bundle [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = q_rc_avg/q_rc_max      for x_abs &gt; 0
K = 1                      otherwise</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Both heat fluxes are taken at the same height.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_6;
