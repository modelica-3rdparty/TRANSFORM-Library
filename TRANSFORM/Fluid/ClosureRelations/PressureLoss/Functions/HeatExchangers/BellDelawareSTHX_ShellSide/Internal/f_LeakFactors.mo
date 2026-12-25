within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function f_LeakFactors "Factors for the viscosity at the wall, laminar and turbulent"
  input SI.ReynoldsNumber Re "Reynolds number of the cross flow";
  input Real a "Transverse pitch over tube diameter";
  input Real b "Longitudinal pitch over tube diameter";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input Real aux1 = 1 "Derivative of Re with respect to the mass flow rate";
  output Real f_zL "Viscosity factor of the laminar part";
  output Real f_zt "Viscosity factor of the turbulent part";
  output Real df_zL_dm_flow "Derivative of f_zL with respect to the mass flow rate";
  output Real df_zt_dm_flow "Derivative of f_zt with respect to the mass flow rate";
protected
  // The exponent of f_zL grows without limit towards Re = 0; it is held below about Re = 0.5, outside the range of the method
  SI.ReynoldsNumber Re_held = (Re^4 + 0.5^4)^0.25;
algorithm
  f_zL := (mu_w/mu)^(0.57/((4*a*b/pi-1)*Re_held)^0.25);
  f_zt :=(mu_w/mu)^0.14;
  df_zL_dm_flow :=-0.25*0.57*(4*a*b/pi - 1)*Modelica.Math.log(mu_w/mu)*f_zL/((4*
    a*b/pi - 1)*Re_held)^(1.25)*(Re/Re_held)^3*aux1;
  df_zt_dm_flow :=0;
  annotation (Documentation(info="<html>
<p>Correction factors for the viscosity at the wall, <code>f_zL</code> for the laminar and <code>f_zt</code> for the turbulent part of the drag, and their derivatives with respect to the mass flow rate. In spite of its name, the function has nothing to do with leakage, which is in <code>f_L_baffact</code>. The equations are on the page of <code>BellDelawareSTHX_ShellSide</code>.</p>
</html>"));
end f_LeakFactors;
