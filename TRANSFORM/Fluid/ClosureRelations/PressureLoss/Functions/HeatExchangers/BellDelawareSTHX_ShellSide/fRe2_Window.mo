within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
function fRe2_Window "f*Re^2 | Shell side | One baffle window"
  input Boolean toggleStaggered "= true for staggered tubes, false for in-line tubes";
  input SI.Length d_B "Diameter of holes in baffles";
  input SI.Length d_o "Outer diameter of tubes";
  input SI.Length D_i "Inside shell diameter";
  input SI.Length D_l "Baffle diameter";
  input SI.Length H "Height of baffle cut";
  input SI.Length s1 "Tube pitch parallel to the baffle edge";
  input SI.Length s2 "Tube pitch perpendicular to the baffle edge";
  input SI.Length S "Distance between baffles";
  input SI.Length e1 "Space between tubes and shell";
  input Real nes "# of shortest connections connecting neighboring tubes";
  input Real n_RW "# of tube rows in a window section";
  input Real n_W "# of tubes in both windows, upper plus lower";
  input Real n_T "Total # of tubes (including blind and support)";
  input SI.DynamicViscosity mu "Upstream dynamic viscosity";
  input SI.DynamicViscosity mu_w "Viscosity of fluid at average wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate";
  output SItf.NonDim fRe2 "Modified friction coefficient (= f*Re^2)";
  output Real dfRe2_dm_flow(unit="s/kg") "Derivative of fRe2 with respect to abs(m_flow)";
protected
  Real a = s1/d_o;
  Real b = s2/d_o;
  SI.Length e = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.gap_TubeRow(toggleStaggered, d_o, s1, s2);
  SI.Area A_E = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_TubeBundle(S, e1, nes, e);
  Real gamma = 2*Modelica.Math.acos(1 - 2*H/D_l)*180/pi;
  Real n_MRWtemp = 0.8*H/s2;
  Real n_MRW = if n_MRWtemp > 2*n_RW then 2*n_RW else n_MRWtemp;
  SI.Area A_W = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_BaffleWindow(d_o, D_i, D_l, H, n_W);
  SI.Length U_W = pi*D_i*gamma/360+pi*d_o*n_W/2;
  SI.Length d_g = 4*A_W/U_W;
  Real f_L=
    Internal.f_L_baffact(
      gamma,
      D_l,
      D_i,
      d_B,
      d_o,
      n_T,
      n_W,
      A_E);
  Real f_zL;
  Real f_zt;
  Real f_z;
  Real f_lam;
  Real f_turb;
  Real f;
  SI.ReynoldsNumber Re "Reynolds number";
  SI.ReynoldsNumber Re_pos "Reynolds number above zero: below 1e-9 fRe2 is linear in the flow";
  Real dRe(unit="s/kg") "Derivative of Re with respect to abs(m_flow)";
  Real df_zL, df_zt, df_z, df "Derivatives with respect to abs(m_flow)";
algorithm
  dRe := d_o/(mu*sqrt(A_E*A_W));
  Re := dRe*abs(m_flow);
  Re_pos := max(Re, 1e-9);
  (f_zL,f_zt,df_zL,df_zt) :=
    Internal.f_LeakFactors(
    Re_pos,
    a,
    b,
    mu,
    mu_w,
    dRe);
  // f_z jumps at Re = 100: without the blend the loss has no unique inverse there
  f_z :=TRANSFORM.Math.spliceTanh(f_zt, f_zL, Re - 100, 20);
  df_z :=TRANSFORM.Math.spliceTanh_der(f_zt, f_zL, Re - 100, 20, df_zt, df_zL, dRe);
  f_lam :=56*d_o/(e*Re_pos)*n_MRW + 52*d_o/(d_g*Re_pos)*(S/d_g) + 2;
  f_turb :=0.6*n_MRW + 2;
  f :=sqrt(f_lam*f_lam + f_turb*f_turb);
  df :=-f_lam*(f_lam - 2)/(f*Re_pos)*dRe;
  fRe2 := Re*Re_pos*f*f_z*f_L;
  dfRe2_dm_flow := (if Re > 1e-9 then 2*Re*dRe*f*f_z + Re*Re*(df*f_z + f*df_z) else dRe*Re_pos*f*f_z)*f_L;
  annotation (Documentation(info="<html>
<p>Friction of the flow through one baffle window, by the Bell-Delaware method in the form of the VDI Heat Atlas. The equations, their range and the meaning of the dimensions are on the page of the package.</p>
</html>"));
end fRe2_Window;
