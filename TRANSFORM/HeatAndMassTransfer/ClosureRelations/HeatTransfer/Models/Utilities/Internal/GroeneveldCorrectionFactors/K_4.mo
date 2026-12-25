within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_4 "Heated length factor"
  input SI.Length D_hyd "Hydraulic diameter of subchannel";
  input SI.Length L_htd "Heated length";
  input SI.Density rho_lsat "Fluid saturation density";
  input SI.Density rho_vsat "Vapor saturation density";
  input SItf.NonDim x_abs "Absolute quality";
  output Real K "Correction factor";
protected
  Real alpha;
algorithm
  alpha := x_abs*rho_lsat/(x_abs*rho_lsat + (1 - x_abs)*rho_vsat);
  if L_htd/D_hyd >= 5 then
    K := exp(D_hyd/L_htd*exp(2*alpha));
  else
    K := 1;
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of the look-up table for a short heated length [IAEA-TECDOC-1203, Table 3.3].</p>
<h4>Equations</h4>
<pre>K = exp(D_hyd/L_htd*exp(2*alpha))       for L_htd/D_hyd &gt;= 5
alpha = x_abs*rho_lsat/(x_abs*rho_lsat + (1 - x_abs)*rho_vsat)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>alpha</code> is the void fraction of the homogeneous model.</li>
<li>For a length of less than five diameters the source gives nothing. There the factor is 1.</li>
<li>Give <code>x_abs</code> between 0 and 1: a thermodynamic quality below zero makes <code>alpha</code> meaningless.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_4;
