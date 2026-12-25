within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function DragCoeff "Drag coefficient of a tube bundle in cross flow"
   import Modelica.Math.exp "Exponential function";
   input Boolean toggleStaggered "= true for staggered tubes, false for in-line";
   input SI.ReynoldsNumber Re "Reynolds number of the cross flow";
   input Real a "Transverse pitch over tube diameter";
   input Real b "Longitudinal pitch over tube diameter";
   input Real c "Diagonal pitch over tube diameter (only for staggered tubes)";
   input Real f_zL "Viscosity factor of the laminar part";
   input Real f_zt "Viscosity factor of the turbulent part";
   input Real df_zL_dm_flow = 0 "Derivative of f_zL with respect to the mass flow rate";
   input Real df_zt_dm_flow = 0 "Derivative of f_zt with respect to the mass flow rate";
   input Real aux1 = 1 "Derivative of Re with respect to the mass flow rate";
   output Real epsilon "Drag coefficient of a tube row";
   output Real depsilon_dm_flow "Derivative of epsilon with respect to the mass flow rate";
protected
  Real f_a1v, f_atv;
  Real f_a1f, f_atf;
  Real epsilon_lam, epsilon_turb;
  Real depsilon_lam_dm_flow, depsilon_turb_dm_flow;
  Real dexp_dm_flow;
algorithm
  if toggleStaggered then
    if b >= 0.5*(2*a+1)^0.5 then
      f_a1v := 280*pi*((b^0.5-0.6)^2+0.75)/((4*a*b-pi)*a^1.6);
    else
      f_a1v := 280*pi*((b^0.5-0.6)^2+0.75)/((4*a*b-pi)*c^1.6);
    end if;
    epsilon_lam :=f_a1v/Re;
    f_atv :=2.5 + 1.2/(a - 0.85)^1.08 + 0.4*(b/a - 1)^3 - 0.01*(a/b - 1)^3;
    epsilon_turb :=f_atv/Re^0.25;
    epsilon :=epsilon_lam*f_zL + epsilon_turb*f_zt*(1 - exp(-(Re + 200)/1000));
    depsilon_lam_dm_flow := -f_a1v*aux1/(Re*Re);
    depsilon_turb_dm_flow := -0.25*f_atv*aux1/Re^1.25;
    dexp_dm_flow :=aux1/1000*exp(-(Re + 200)/1000);
    depsilon_dm_flow :=depsilon_lam_dm_flow*f_zL + epsilon_lam*df_zL_dm_flow +
      depsilon_turb_dm_flow*f_zt*(1 - exp(-(Re + 200)/1000)) + epsilon_turb*
      df_zt_dm_flow*(1 - exp(-(Re + 200)/1000)) + epsilon_turb*f_zt*
      dexp_dm_flow;
  else
    f_a1f :=280*pi*((b^0.5 - 0.6)^2 + 0.75)/((4*a*b - pi)*a^1.6);
    epsilon_lam :=f_a1f/Re;
    f_atf :=(0.22 + 1.2*(1 - 0.94/b)^0.6/(a - 0.85)^1.3)*10^(0.47*(b/a - 1.5))
     + 0.03*(a - 1)*(b - 1);
    epsilon_turb :=f_atf/Re^(0.1*b/a);
    epsilon :=epsilon_lam*f_zL + epsilon_turb*f_zt*(1 - exp(-(Re + 1000)/2000));
    depsilon_lam_dm_flow := -f_a1f*aux1/(Re*Re);
    depsilon_turb_dm_flow := -(0.1*b/a)*f_atf*aux1/Re^(0.1*b/a+1);
    dexp_dm_flow :=aux1/2000*exp(-(Re + 1000)/2000);
    depsilon_dm_flow :=depsilon_lam_dm_flow*f_zL + epsilon_lam*df_zL_dm_flow +
      depsilon_turb_dm_flow*f_zt*(1 - exp(-(Re + 1000)/2000)) + epsilon_turb*
      df_zt_dm_flow*(1 - exp(-(Re + 1000)/2000)) + epsilon_turb*f_zt*
      dexp_dm_flow;
  end if;
  annotation (Documentation(info="<html>
<p>Drag coefficient of one tube row in cross flow and its derivative with respect to the mass flow rate, as used inside <code>fRe2_CentralCross</code> and <code>fRe2_EndCross</code>. The equations are on the page of <code>BellDelawareSTHX_ShellSide</code>. With <code>aux1 = 1</code> the second result is the derivative with respect to the Reynolds number. The Reynolds number must be above zero.</p>
</html>"));
end DragCoeff;
