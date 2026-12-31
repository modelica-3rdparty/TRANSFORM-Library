within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow;
function Nu_BriggsYoung_FlowAcrossFinnedTubeBanks "Briggs and Young | Flow across staggered banks of tubes with round fins | 0.134*Re_Dmax^0.681*Pr^(1/3)*(s/H)^0.2*(s/th_fin)^0.1134"
  input SI.ReynoldsNumber Re "Reynolds number of the velocity in front of the bank, based on D";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.Length D "Outer diameter of the tubes without fins";
  input SI.Length D_fin "Outer diameter of the fins";
  input SI.Length th_fin "Fin thickness";
  input SI.Length pitch_fin "Distance between fin centers along the tube";
  input SI.Length S_T "Transverse (within same row) tube pitch";
  input SI.Length S_L "Longitudinal (between rows) tube pitch";
  output SI.NusseltNumber Nu "Nusselt number based on D, for the surface of fins and open tube";
protected
  SI.Length S_D=sqrt(S_L^2 + 0.25*S_T^2) "Shortest distance between tube centers of neighboring tube rows";
  SI.Length s=pitch_fin - th_fin "Gap between two fins";
  SI.Length H=0.5*(D_fin - D) "Fin height";
  SI.Length blocked=D + (D_fin - D)*th_fin/pitch_fin "Mean width of a tube with its fins, seen in flow direction";
  SI.ReynoldsNumber Re_Dmax "Reynolds number of the velocity in the narrowest gap";
algorithm
  assert(D_fin > D, "D_fin must be larger than the tube diameter D.");
  assert(s > 0 and min({S_T,S_D,2*S_L}) >= (1 - 1e-6)*D_fin, "The fins of the bank overlap: S_T, the diagonal distance sqrt(S_L^2 + (S_T/2)^2) and 2*S_L must not be smaller than the fin diameter D_fin, and pitch_fin must be larger than th_fin.");
  // Level below 100, far outside the range: a power law has an infinite slope at zero, and a fluid at rest that expands would drive its own heat transfer
  Re_Dmax := TRANSFORM.Math.smoothMax_quadratic(abs(Re)*S_T/min(S_T - blocked, 2*(S_D - blocked)), 50, 50);
  Nu := 0.134*Re_Dmax^0.681*Pr^(1/3)*(s/H)^0.2*(s/th_fin)^0.1134;
  annotation (Documentation(info="<html>
<p>Average Nusselt number of air or another gas that flows across a staggered bank of tubes with round fins, from the correlation of Briggs and Young [Briggs1963]. The fins are rings or a wound strip.</p>
<h4>Equations</h4>
<pre>
Nu = 0.134*Re_Dmax^0.681*Pr^(1/3)*(s/H)^0.2*(s/th_fin)^0.1134
s = pitch_fin - th_fin
H = (D_fin - D)/2
</pre>
<p><code>Re_Dmax</code> belongs to the velocity in the narrowest gap between the finned tubes, in the row or on the diagonal, and to the tube diameter <code>D</code>. It follows from <code>Re</code>. Below 100 it levels out to 50 for a gas at rest, so that the slope stays finite.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Measured with six rows or more, tubes in equilateral triangles, and <code>Re_Dmax</code> from 1100 to 18000, with tubes of 11 to 41 mm, pitches of 25 to 111 mm, and fins 1.4 to 17 mm high and 0.3 to 2 mm thick with gaps of 1.3 to 4.1 mm. There is no message outside this range.</li>
<li>The heat transfer coefficient holds for the surface of the fins and the open tube. The efficiency of the fins is not in it.</li>
</ul>
<h4>References</h4>
<p>[Briggs1963] Briggs, D. E. and Young, E. H. <i>Convection Heat Transfer and Pressure Drop of Air Flowing across Triangular Pitch Banks of Finned Tubes</i>. Chemical Engineering Progress Symposium Series 59 (41), 1-10, 1963.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/SinglePhase/ExternalFlow/Nu_BriggsYoung_FlowAcrossFinnedTubeBanks.html\">Heat transfer across a bank of finned tubes (Briggs and Young)</a> (web page).</p>
</html>"));
end Nu_BriggsYoung_FlowAcrossFinnedTubeBanks;
