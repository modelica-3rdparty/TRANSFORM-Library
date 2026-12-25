within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
function Biasi_quality "Biasi | Critical quality | Round tubes"
  input SItf.MassFlux G "Mass flux";
  input SI.Pressure p "Pressure";
  input SI.Length L_B "Length of pipe in two phase region (boiling length)";
  input SI.Length D_htd "Heated diameter";
  input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
  input SI.Length perimeter = Modelica.Constants.pi*D_htd "Wetted perimeter";
  input SI.Length perimeter_htd = Modelica.Constants.pi*D_htd "Heated perimeter";
  input SItf.NonDim R_f = 1 "Radial peaking factor";
  output SI.HeatFlux x_CHF "Critical quality prediction";
protected
  Real p_bar = p/100000 "[Pa] to [bar]";
  Real fp = 0.7249 + 0.099*p_bar*exp(-0.032*p_bar);
  Real hp = -1.159 + 0.149*p_bar*exp(-0.019*p_bar) + 8.99*p_bar/(10 + p_bar^2);
 //CISE-GE correlation
  Real A1 = 1.0;
  Real B1 = (1.048*10^(-8)*G^(1.6)*D_htd^(1.4)*h_lv)/hp;
  Real A2 = 1.468*fp/G^(1/6);
  Real B2 = 5.707*10^(-8)*G^(7/6)*D_htd^(1.4)*h_lv;
  Real x_CHF_1;
  Real x_CHF_2;
algorithm
  if L_B > 0 then
      x_CHF_1 :=A1*L_B/(B1 + L_B)*(perimeter_htd/perimeter)*sqrt(1/R_f);
      x_CHF_2 :=A2*L_B/(B2 + L_B)*(perimeter_htd/perimeter)*sqrt(1/R_f);
  else
      x_CHF_1 :=0.75;
      x_CHF_2 :=0.75;
  end if;
  // The larger of the two, but below 300 kg/(m2.s) the relation for high quality alone
  x_CHF :=if G < 300 then x_CHF_1 else max(x_CHF_1, x_CHF_2);
  annotation (Documentation(info="<html>
<p>Quality at which the heat flux becomes critical at the end of the boiling length <code>L_B</code>, from the correlation of Biasi for uniformly heated round tubes [Jauregui2022].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Range of the correlation [Jauregui2022, p. 2]:</li>
</ul>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Diameter</td><td>3 to 37.5 mm</td></tr>
<tr><td>Length</td><td>0.2 to 6 m</td></tr>
<tr><td>Pressure</td><td>0.27 to 14 MPa</td></tr>
<tr><td>Mass flux</td><td>100 to 6000 kg/(m2.s)</td></tr>
<tr><td>Quality</td><td>1/(1 + rho_l/rho_g) to 1</td></tr>
</table>
<ul>
<li>The exponent 1.4 of the diameter is the one for tubes of 10 mm or more. Smaller tubes need another exponent [Jauregui2022, Eq. 7].</li>
<li>Below 300 kg/(m2.s) the relation for high quality is used alone [Jauregui2017, Eq. 1], above it the larger of the two results. The result can jump at this mass flux.</li>
<li>A result above 1 means that no critical quality is reached in this length.</li>
<li>For <code>L_B</code> of zero or less, the result is 0.75. This is a fixed number, not a value of the correlation.</li>
</ul>
<h4>References</h4>
<p>[Jauregui2017] Jauregui Chavez, V., Imke, U., Jimenez, J. and Sanchez-Espinoza, V. <i>Implementation and validation of CHF models in the two-phase flow porous media code TWOPORFLOW</i>. 17th International Topical Meeting on Nuclear Reactor Thermal Hydraulics (NURETH-17), 2017. https://publikationen.bibliothek.kit.edu/1000079291</p>
<p>[Jauregui2022] Jauregui Chavez, V., Imke, U. and Sanchez-Espinoza, V. H. <i>Implementation and validation of CHF-models in the two-phase porous-media code TWOPORFLOW</i>. Nuclear Engineering and Design 388, 111631, 2022. https://doi.org/10.1016/j.nucengdes.2021.111631</p>
</html>"));
end Biasi_quality;
