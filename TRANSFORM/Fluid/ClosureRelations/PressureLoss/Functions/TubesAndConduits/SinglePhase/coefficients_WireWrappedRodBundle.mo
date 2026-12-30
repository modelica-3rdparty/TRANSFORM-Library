within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function coefficients_WireWrappedRodBundle
  "Friction coefficients of fRe2_WireWrappedRodBundle from the sizes of the rod bundle"
  extends TRANSFORM.Icons.Function;
  input SI.Length D_rod "Rod diameter";
  input SI.Length D_wire "Wire diameter, 0 for bare rods";
  input SI.Length pitch "Distance between the rod centers";
  input SI.Length lead "Axial length of one turn of the wire, not used for bare rods";
  input SI.Length distance_wall=pitch "Rod diameter plus gap between an outer rod and the duct wall";
  input Real nChannels[3]={1,0,0} "Number of interior, edge and corner channels, {6*n^2,6*n,6} for a bundle with n rings of rods";
  output Real C_lam "f*Re in laminar flow";
  output Real C_turb "f*Re^0.18 in turbulent flow";
  output SI.ReynoldsNumber Re_lam "End of laminar flow";
  output SI.ReynoldsNumber Re_turb "Begin of turbulent flow";
protected
  constant Real pi=Modelica.Constants.pi;
  // Bare rods: C = a + b*x + c*x^2; rows: interior, edge, corner
  constant Real data_lam_low[3,3]=[26.00,888.2,-3334; 26.18,554.5,-1480; 26.98,1636,-10050] "Laminar, x < 0.1";
  constant Real data_lam_high[3,3]=[62.97,216.9,-190.2; 44.40,256.7,-267.6; 87.26,38.59,-55.12] "Laminar, x >= 0.1";
  constant Real data_turb_low[3,3]=[0.09378,1.398,-8.664; 0.09377,0.8732,-3.341; 0.1004,1.625,-11.85] "Turbulent, x < 0.1";
  constant Real data_turb_high[3,3]=[0.1458,0.03632,-0.03333; 0.1430,0.04199,-0.04428; 0.1499,0.006706,-0.009567] "Turbulent, x >= 0.1";
  SI.Area A[3] "Flow area of one channel";
  SI.Area A_bare[3] "Flow area of one channel without wire";
  SI.Length S[3] "Wetted perimeter of one channel";
  SI.Length S_bare[3] "Wetted perimeter of one channel without wire";
  SI.Length D[3] "Hydraulic diameter of one channel";
  SI.Length D_all "Hydraulic diameter of all channels together";
  Real x[3]={pitch,distance_wall,distance_wall}/D_rod - ones(3);
  Real Cs_lam[3] "f*Re of each channel in laminar flow";
  Real Cs_turb[3] "f*Re^0.18 of each channel in turbulent flow";
  Real W_drag "Drag of the wires in the interior channels, turbulent";
  Real W_sweep "Swirl along the duct wall in the edge and corner channels";
  SI.Area A_wire[3]=pi*(D_rod + D_wire)*D_wire*{1/6,1/4,1/6} "Projected area of the wires in one channel";
  Real tan2=if D_wire > 0 then (pi*(D_rod + D_wire)/lead)^2 else 0 "Squared tangent of the angle between the wire and the rod axis";
  Real share[3] "Share of each kind of channel in the flow area";
algorithm
  (A,S) := TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.channels_WireWrappedRodBundle(D_rod, D_wire, pitch, lead, distance_wall);
  (A_bare,S_bare) := TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.channels_WireWrappedRodBundle(D_rod, 0, pitch, lead, distance_wall);
  D := {4*A[i]/S[i] for i in 1:3};
  for i in 1:3 loop
    Cs_lam[i] := if x[i] < 0.1 then data_lam_low[i, :]*{1,x[i],x[i]^2} else data_lam_high[i, :]*{1,x[i],x[i]^2};
    Cs_turb[i] := if x[i] < 0.1 then data_turb_low[i, :]*{1,x[i],x[i]^2} else data_turb_high[i, :]*{1,x[i],x[i]^2};
  end for;
  if D_wire > 0 then
    W_drag := (19.56 - 98.71*D_wire/D_rod + 303.47*(D_wire/D_rod)^2)*(lead/D_rod)^(-0.541);
    W_sweep := 19 - 11*log10(lead/D_rod);
    Cs_lam := {Cs_lam[1]*S_bare[1]/S[1] + 1.4*W_drag*3*A_wire[1]/A_bare[1]*D[1]/lead*D[1]/D_wire,
              Cs_lam[2]*(1 + W_sweep*A_wire[2]/A_bare[2]*tan2),
              Cs_lam[3]*(1 + W_sweep*A_wire[3]/A_bare[3]*tan2)};
    Cs_turb := {Cs_turb[1]*S_bare[1]/S[1] + W_drag*3*A_wire[1]/A_bare[1]*D[1]/lead*(D[1]/D_wire)^0.18,
               Cs_turb[2]*(1 + W_sweep*A_wire[2]/A_bare[2]*tan2)^1.41,
               Cs_turb[3]*(1 + W_sweep*A_wire[3]/A_bare[3]*tan2)^1.41};
  end if;
  // All channels have the same pressure drop; their mass flow rates add up
  D_all := 4*(nChannels*A)/(nChannels*S);
  share := {nChannels[i]*A[i]/(nChannels*A) for i in 1:3};
  C_lam := D_all^2/sum(share[i]*D[i]^2/Cs_lam[i] for i in 1:3);
  C_turb := D_all^1.18/sum(share[i]*(D[i]^1.18/Cs_turb[i])^(1/1.82) for i in 1:3)^1.82;
  Re_lam := 320*10^(pitch/D_rod - 1);
  Re_turb := 10000*10^(0.7*(pitch/D_rod - 1));
  annotation (Documentation(info="<html>
<p>Coefficients of the friction of the flow along the rods of a hexagonal bundle with a wire wound around each rod, for <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_WireWrappedRodBundle\">fRe2_WireWrappedRodBundle</a>: the correlation of Cheng and Todreas [Todreas1984] with the changes of 2018 [Chen2018]. For one kind of channel or for the whole bundle; several channels are joined so that all have the same pressure drop.</p>
<h4>Use</h4>
<ul>
<li><code>nChannels</code> chooses the channels: <code>{1,0,0}</code> interior, <code>{0,1,0}</code> edge, <code>{0,0,1}</code> corner, and <code>{6*n^2,6*n,6}</code> a bundle with <code>n</code> rings of rods around the center rod.</li>
<li>Flow areas and perimeters: <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.channels_WireWrappedRodBundle\">channels_WireWrappedRodBundle</a>. In a pipe: <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_WireWrappedRodBundle\">SinglePhase_WireWrappedRodBundle</a>.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For 7 to 217 rods, <code>pitch/D_rod</code> of 1.0 to 1.42 and <code>lead/D_rod</code> of 8 to 52.</li>
</ul>
<h4>References</h4>
<p>[Todreas1984] Todreas, N. E., Cheng, S. K. and Basehore, K. <i>Coolant Mixing in LMFBR Rod Bundles and Outlet Plenum Mixing Transients</i>. Final report DOE/ET/37240-109FR, 1984. https://www.osti.gov/servlets/purl/6006053</p>
<p>[Chen2018] Chen, S. K., Chen, Y. M. and Todreas, N. E. <i>The upgraded Cheng and Todreas correlation for pressure drop in hexagonal wire-wrapped rod bundles</i>. Nuclear Engineering and Design 335, 2018, pp. 356-373.</p>
</html>"));
end coefficients_WireWrappedRodBundle;
