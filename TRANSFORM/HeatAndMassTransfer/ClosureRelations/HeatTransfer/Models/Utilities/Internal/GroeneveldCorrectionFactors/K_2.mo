within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_2 "Bundle geometry factor"
  input SI.Length D_htr "Heater element diameter";
  input SI.Length Pitch "Center distance between heating elements";
  input SItf.NonDim x_abs "Absolute quality";
  output Real K "Correction factor";
protected
  SI.Length delta;
  Real arg;
algorithm
  assert(Pitch >= D_htr,"Pitch must be >= D_htr");
  delta := Pitch - D_htr;
  arg := (0.5 + 2*delta/D_htr)*exp(-max(0, x_abs)^(1/3)/2);
  K := min(1.0, arg);
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table, which is for a tube, for a bundle of rods [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = min(1, (0.5 + 2*(Pitch - D_htr)/D_htr)*exp(-x_abs^(1/3)/2))</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Below saturation, <code>x_abs</code> counts as zero.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_2;
