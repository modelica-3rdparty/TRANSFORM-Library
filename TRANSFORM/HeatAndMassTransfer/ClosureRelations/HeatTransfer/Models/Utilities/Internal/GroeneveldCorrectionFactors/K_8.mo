within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
function K_8
  "Vertical low-flow factor, on the critical heat flux of pool boiling"
  input SItf.MassFlux G "Mass flux, negative for downward flow";
  input SI.Density rho_lsat "Fluid saturation density";
  input SI.Density rho_vsat "Vapor saturation density";
  input SItf.NonDim x_abs "Absolute quality";
  output Real K "Correction factor";
protected
  Real alpha;
  Real C_1;
algorithm
  alpha := x_abs*rho_lsat/(x_abs*rho_lsat + (1 - x_abs)*rho_vsat);
  if alpha < 0.8 then
    C_1 := 1.0;
  else
    C_1 := (0.8 + 0.2*rho_lsat/rho_vsat)/(alpha + (1 - alpha)*rho_lsat/rho_vsat);
  end if;
  if G > -400 and G < 0 then
    K := (1 - alpha)*C_1;
  else
    K := 1;
  end if;
  annotation (Documentation(info="<html>
<p>Factor on the critical heat flux of pool boiling, which is the look-up table at no flow and a quality of 0, for steam and water that hardly move or flow slowly downward [IAEA-TECDOC-1203, Table 3.3]. It is 1 outside <code>-400 &lt; G &lt; 0</code>, in kg/(m2.s).</p>
<h4>Equations</h4>
<pre>K = (1 - alpha)*C_1
C_1 = 1                                                                         for alpha &lt; 0.8
C_1 = (0.8 + 0.2*rho_lsat/rho_vsat)/(alpha + (1 - alpha)*rho_lsat/rho_vsat)     for alpha &gt;= 0.8</pre>
<p><code>alpha</code> is the void fraction of the homogeneous model.</p>
<h4>Use</h4>
<ul>
<li>It is not a factor on the value of the table at the given flow and quality. <code>Groeneveld2006LUT</code> interpolates over the mass flux between that value and the pool boiling value times this factor.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
</html>"));
end K_8;
