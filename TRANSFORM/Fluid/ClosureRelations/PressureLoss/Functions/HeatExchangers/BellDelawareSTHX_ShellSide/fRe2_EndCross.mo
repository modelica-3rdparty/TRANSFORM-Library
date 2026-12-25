within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
function fRe2_EndCross "f*Re^2 | Shell side | Cross flow between tube sheet and baffle"
  input Boolean toggleStaggered "= true for staggered tubes, false for in-line tubes";
  input SI.Length d_o "Outer diameter of tubes";
  input SI.Length D_i "Inside shell diameter";
  input SI.Length DB "Tube bundle diameter";
  input SI.Length s1 "Tube pitch parallel to the baffle edge";
  input SI.Length s2 "Tube pitch perpendicular to the baffle edge";
  input SI.Length S "Distance between baffles";
  input SI.Length S_E
    "Distance between a tube sheet and the next baffle";
  input SI.Length e1 "Space between tubes and shell";
  input Real nes "# of shortest connections connecting neighboring tubes";
  input Real n_MR "# of main resistances in the cross flow path";
  input Real n_MRE "# of main resistances in end cross flow path";
  input Real n_s "# of pairs of sealing strips";
  input SI.DynamicViscosity mu "Upstream dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity of fluid at average wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate";
  output SItf.NonDim fRe2 "Modified friction coefficient (= f*Re^2)";
  output Real dfRe2_dm_flow(unit="s/kg") "Derivative of fRe2 with respect to abs(m_flow)";
protected
  Real a = s1/d_o;
  Real b = s2/d_o;
  Real c = ((a/2)^2 + b^2)^(0.5);
  SI.Length e = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.gap_TubeRow(toggleStaggered, d_o, s1, s2);
  SI.Area A_E = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_TubeBundle(S, e1, nes, e);
  SI.Area A_B = if e<(D_i-DB) then S*(D_i-DB-e) else 0;
  Real R_B = A_B/A_E;
  Real R_S = n_s/n_MR;
  // R_S = 0 is a case of its own: the derivative of the power is infinite there
  Real k_B = if R_S <= 0 then R_B elseif R_S < 0.5 then R_B*(1 - (2*R_S)^(1/3)) else 0;
  Real beta;
  Real f_B;
  Real f_zL;
  Real f_zt;
  Real epsilon;
  SI.ReynoldsNumber Re "Reynolds number";
  SI.ReynoldsNumber Re_pos "Reynolds number above zero: below 1e-9 fRe2 is linear in the flow";
  Real dRe(unit="s/kg") "Derivative of Re with respect to abs(m_flow)";
  Real dbeta, df_B, df_zL, df_zt, depsilon "Derivatives with respect to abs(m_flow)";
algorithm
  dRe := d_o/(mu*A_E)*(S/S_E);
  Re := dRe*abs(m_flow);
  Re_pos := max(Re, 1e-9);
  // beta jumps at Re = 100: without the blend the loss has no unique inverse there
  beta :=TRANSFORM.Math.spliceTanh(3.7, 4.5, Re - 100, 20);
  dbeta :=TRANSFORM.Math.spliceTanh_der(3.7, 4.5, Re - 100, 20, 0, 0, dRe);
  f_B :=exp(-beta*k_B);
  df_B :=-dbeta*k_B*f_B;
  (f_zL,f_zt,df_zL,df_zt) :=
    Internal.f_LeakFactors(
      Re_pos,
      a,
      b,
      mu,
      mu_w,
      dRe);
  (epsilon,depsilon) :=
    Internal.DragCoeff(
      toggleStaggered,
      Re_pos,
      a,
      b,
      c,
      f_zL,
      f_zt,
      df_zL,
      df_zt,
      dRe);
  fRe2 := Re*Re_pos*epsilon*n_MRE*f_B;
  dfRe2_dm_flow := (if Re > 1e-9 then 2*Re*dRe*epsilon + Re*Re*depsilon else dRe*Re_pos*epsilon)*n_MRE*f_B
     + Re*Re_pos*epsilon*n_MRE*df_B;
  annotation (Documentation(info="<html>
<p>Friction of the cross flow through the tube bundle between a tube sheet and the next baffle, by the Bell-Delaware method in the form of the VDI Heat Atlas. The equations, their range and the meaning of the dimensions are on the page of the package.</p>
</html>"));
end fRe2_EndCross;
