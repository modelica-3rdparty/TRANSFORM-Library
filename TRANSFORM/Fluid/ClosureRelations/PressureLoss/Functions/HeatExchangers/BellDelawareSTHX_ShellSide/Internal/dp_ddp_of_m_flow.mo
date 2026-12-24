within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function dp_ddp_of_m_flow "Pressure loss of the whole shell side and its derivative"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate, positive from port a to port b";
  output SI.PressureDifference dp "Pressure loss, positive for flow from port a to port b";
  output Real ddp_dm_flow(unit="Pa.s/kg") "Derivative of dp with respect to m_flow";
protected
  Real fRe2, dfRe2 "One part of the loss and its derivative";
  Real sum_fRe2 "Sum of the parts, each as fRe2 times (d_o/d)^2";
  Real sum_dfRe2 "Derivative of the sum with respect to abs(m_flow)";
algorithm
  // Also checked in BaffledShell_Sizes, but the divisions below come first
  assert(shell.n_MR > 0, "Baffled shell: nes, n_MR and n_MRE must be larger than 0.");
  assert(shell.S_E_a > 0 and shell.S_E_b > 0, "Baffled shell: S_E_a and S_E_b must be larger than 0.");
  // Central cross flow, once between each pair of neighboring baffles
  (fRe2,dfRe2) := fRe2_CentralCross(
    toggleStaggered=shell.toggleStaggered, d_B=shell.d_B, D_i=shell.D_i, D_l=shell.D_l, DB=shell.DB, H=shell.H,
    s1=shell.s1, s2=shell.s2, S=shell.S, e1=shell.e1, nes=shell.nes, n_W=shell.n_W, n_T=shell.n_T,
    n_MR=shell.n_MR, n_s=shell.n_s, mu=mu, mu_w=mu_w, m_flow=m_flow, d_o=shell.d_o);
  sum_fRe2 := (shell.nBaffles - 1)*fRe2;
  sum_dfRe2 := (shell.nBaffles - 1)*dfRe2;
  // End cross flow, at each tube sheet
  for S_E in {shell.S_E_a,shell.S_E_b} loop
    (fRe2,dfRe2) := fRe2_EndCross(
      toggleStaggered=shell.toggleStaggered, d_o=shell.d_o, D_i=shell.D_i, DB=shell.DB, s1=shell.s1, s2=shell.s2,
      S=shell.S, S_E=S_E, e1=shell.e1, nes=shell.nes, n_MR=shell.n_MR, n_MRE=shell.n_MRE, n_s=shell.n_s,
      mu=mu, mu_w=mu_w, m_flow=m_flow);
    sum_fRe2 := sum_fRe2 + fRe2;
    sum_dfRe2 := sum_dfRe2 + dfRe2;
  end for;
  // Window, one at each baffle
  (fRe2,dfRe2) := fRe2_Window(
    toggleStaggered=shell.toggleStaggered, d_B=shell.d_B, d_o=shell.d_o, D_i=shell.D_i, D_l=shell.D_l, H=shell.H,
    s1=shell.s1, s2=shell.s2, S=shell.S, e1=shell.e1, nes=shell.nes, n_RW=shell.n_RW, n_W=shell.n_W, n_T=shell.n_T,
    mu=mu, mu_w=mu_w, m_flow=m_flow);
  sum_fRe2 := sum_fRe2 + shell.nBaffles*fRe2;
  sum_dfRe2 := sum_dfRe2 + shell.nBaffles*dfRe2;
  // Nozzles: the one that the flow enters by has the larger coefficient
  if shell.d_N_a > 0 then
    (fRe2,dfRe2) := fRe2_Nozzle(d_N=shell.d_N_a, d_o=shell.d_o, n_T=shell.n_T, D_i=shell.D_i, D_BE=shell.D_BE,
      mu=mu, m_flow=m_flow, isReducingNozzle=m_flow >= 0);
    sum_fRe2 := sum_fRe2 + fRe2*(shell.d_o/shell.d_N_a)^2;
    sum_dfRe2 := sum_dfRe2 + dfRe2*(shell.d_o/shell.d_N_a)^2;
  end if;
  if shell.d_N_b > 0 then
    (fRe2,dfRe2) := fRe2_Nozzle(d_N=shell.d_N_b, d_o=shell.d_o, n_T=shell.n_T, D_i=shell.D_i, D_BE=shell.D_BE,
      mu=mu, m_flow=m_flow, isReducingNozzle=m_flow < 0);
    sum_fRe2 := sum_fRe2 + fRe2*(shell.d_o/shell.d_N_b)^2;
    sum_dfRe2 := sum_dfRe2 + dfRe2*(shell.d_o/shell.d_N_b)^2;
  end if;
  dp := mu^2/(2*rho*shell.d_o^2)*(if m_flow >= 0 then sum_fRe2 else -sum_fRe2);
  ddp_dm_flow := mu^2/(2*rho*shell.d_o^2)*sum_dfRe2;
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Sum of the parts of the shell side loss, used by <code>dp_of_m_flow</code>, <code>m_flow_of_dp</code> and their derivatives. The equation is on the page of <code>dp_of_m_flow</code>.</p>
</html>"));
end dp_ddp_of_m_flow;
