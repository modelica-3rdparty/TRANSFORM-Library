within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function f_LeakFactors "Factors for the viscosity at the wall, laminar and turbulent"
  input SI.ReynoldsNumber Re;
  input Real a;
  input Real b;
  input SI.DynamicViscosity mu;
  input SI.DynamicViscosity mu_w;
  input Real aux1 = 1 "Derivative of Re with respect to the mass flow rate";
  output Real f_zL;
  output Real f_zt;
  output Real df_zL_dm_flow;
  output Real df_zt_dm_flow;
protected
  // The exponent of f_zL grows without limit towards Re = 0; it is held below about Re = 0.5, outside the range of the method
  SI.ReynoldsNumber Re_held = (Re^4 + 0.5^4)^0.25;
algorithm
  f_zL := (mu_w/mu)^(0.57/((4*a*b/pi-1)*Re_held)^0.25);
  f_zt :=(mu_w/mu)^0.14;
  df_zL_dm_flow :=-0.25*0.57*(4*a*b/pi - 1)*Modelica.Math.log(mu_w/mu)*f_zL/((4*
    a*b/pi - 1)*Re_held)^(1.25)*(Re/Re_held)^3*aux1;
  df_zt_dm_flow :=0;
end f_LeakFactors;
