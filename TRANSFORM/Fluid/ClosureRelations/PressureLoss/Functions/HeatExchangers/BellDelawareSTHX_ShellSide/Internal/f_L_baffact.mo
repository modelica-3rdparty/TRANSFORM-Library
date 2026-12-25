within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function f_L_baffact "Factor for leakage through the gaps at a baffle"
  input Real gamma;
  input SI.Length D_l;
  input SI.Length D_i;
  input SI.Length d_B;
  input SI.Length d_o;
  input Real n_T;
  input Real n_W;
  input SI.Area A_E;
  output Real f_L;
protected
  SI.Area A_GSB;
  SI.Area A_SG;
  Real R_L;
  Real R_M;
  Real r;
algorithm
(A_SG,A_GSB) :=TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_BaffleGaps(d_o, d_B, D_i, D_l, gamma*pi/180, n_T, n_W);
if A_SG < 1e-9*A_E then
  f_L :=1.0;
else
  R_L :=A_SG/A_E;
  R_M :=A_GSB/A_SG;
  r :=-0.15*(1 + R_M) + 0.8;
  f_L := Modelica.Math.exp(-1.33*(1 + R_M)*R_L^r);
end if;
  annotation (Documentation(info="<html>
<p>Factor by which the flow that leaks through the gaps at a baffle, between baffle and shell and between the tubes and their holes, lowers the pressure loss: 1 without gaps, smaller with them. It is used inside <code>fRe2_CentralCross</code> and <code>fRe2_Window</code>. The equation is on the page of <code>BellDelawareSTHX_ShellSide</code>.</p>
</html>"));
end f_L_baffact;
