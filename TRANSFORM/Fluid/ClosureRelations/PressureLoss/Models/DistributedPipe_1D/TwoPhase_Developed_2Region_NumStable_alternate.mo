within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
model TwoPhase_Developed_2Region_NumStable_alternate
  "Two Phase | Fully Developed | 2 Region - Laminar & Turbulent | Homogeneous mixture viscosity"
  extends PartialTwoPhase;
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_IN_con[
    nFM] IN_con(
    length=dlengths,
    diameter_a=dimensions[1:nFM],
    diameter_b=dimensions[2:nFM + 1],
    crossArea_a=crossAreas[1:nFM],
    crossArea_b=crossAreas[2:nFM + 1],
    roughness_a=roughnesses[1:nFM],
    roughness_b=roughnesses[2:nFM + 1],
    each Re_turbulent=Re_turb)
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_IN_var[
    nFM] IN_var(
    rho_a=ds_a,
    rho_b=ds_b,
    rho_lsat_a=ds_lsat_a,
    rho_lsat_b=ds_lsat_b,
    rho_vsat_a=ds_vsat_a,
    rho_vsat_b=ds_vsat_b,
    mu_a=mus_a,
    mu_b=mus_b,
    mu_lsat_a=mus_lsat_a,
    mu_lsat_b=mus_lsat_b,
    mu_vsat_a=mus_vsat_a,
    mu_vsat_b=mus_vsat_b,
    x_abs_a=x_abs_a,
    x_abs_b=x_abs_b)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  // Parameters
  parameter SI.AbsolutePressure dp_nominal(start=1, fixed=false)
    "Pressure drop at m_flow_nominal, calculated" annotation (Dialog(tab="Advanced", group="Nominal Conditions", enable=false));
  parameter SI.MassFlowRate m_flow_nominal=1e2*m_flow_small
    "Nominal mass flow rate of one pipe, for the start solution"
    annotation (Dialog(tab="Advanced", group="Nominal Conditions"));
  parameter Boolean use_d_nominal=false
    "= true to use d_nominal, false the density of the medium" annotation (
      Dialog(tab="Advanced", group="Nominal Conditions"), Evaluate=true);
  parameter SI.Density d_nominal=Medium.density_phX(
      Medium.p_default,
      Medium.h_default,
      Medium.X_default)
    "Nominal density (e.g., rho_liquidWater = 995, rho_air = 1.2)" annotation (
      Dialog(
      tab="Advanced",
      group="Nominal Conditions",
      enable=use_d_nominal));
  parameter Boolean use_mu_nominal=false
    "= true to use mu_nominal, false the viscosity of the medium or of the homogeneous mixture" annotation (
     Dialog(tab="Advanced", group="Nominal Conditions"), Evaluate=true);
  parameter SI.DynamicViscosity mu_nominal=Medium.dynamicViscosity(
      Medium.setState_phX(
      Medium.p_default,
      Medium.h_default,
      Medium.X_default))
    "Nominal dynamic viscosity (e.g., mu_liquidWater = 1e-3, mu_air = 1.8e-5)"
    annotation (Dialog(
      tab="Advanced",
      group="Nominal Conditions",
      enable=use_mu_nominal));
  parameter Boolean continuousFlowReversal=if use_d_nominal and use_mu_nominal
       then true else false
    "= true if the pressure loss is continuous around zero flow" annotation (
      Dialog(tab="Advanced", group="Nominal Conditions"), Evaluate=true);
  parameter Boolean useUpstreamScheme=true
    "= false to average upstream and downstream properties across flow segments"
    annotation (Dialog(tab="Advanced"), Evaluate=true);
  SI.DynamicViscosity mus[nFM];
  SI.DynamicViscosity mus_a[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mus_mix[1:nFM] "Viscosity for friction, homogeneous mixture";
  SI.DynamicViscosity mus_b[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mus_mix[2:nFM + 1] "Viscosity for friction, homogeneous mixture";
  SI.Density ds[nFM];
  SI.Density ds_a[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[1:nFM].d;
  SI.Density ds_b[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[2:nFM + 1].d;
  SI.Density ds_lsat_a[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[1:nFM].rho_lsat;
  SI.Density ds_lsat_b[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[2:nFM + 1].rho_lsat;
  SI.Density ds_vsat_a[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[1:nFM].rho_vsat;
  SI.Density ds_vsat_b[nFM]=if use_d_nominal then fill(d_nominal, nFM) else
      mediaProps[2:nFM + 1].rho_vsat;
  SI.DynamicViscosity mus_lsat_a[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mediaProps[1:nFM].mu_lsat;
  SI.DynamicViscosity mus_lsat_b[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mediaProps[2:nFM + 1].mu_lsat;
  SI.DynamicViscosity mus_vsat_a[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mediaProps[1:nFM].mu_vsat;
  SI.DynamicViscosity mus_vsat_b[nFM]=if use_mu_nominal then fill(mu_nominal, nFM)
       else mediaProps[2:nFM + 1].mu_vsat;
  SItf.NonDim x_abs_a[nFM]= mediaProps[1:nFM].x_abs;
  SItf.NonDim x_abs_b[nFM]= mediaProps[2:nFM + 1].x_abs;
protected
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_IN_var
    IN_var_nominal(
    rho_a=d_nominal,
    rho_b=d_nominal,
    rho_lsat_a=d_nominal,
    rho_lsat_b=d_nominal,
    rho_vsat_a=d_nominal,
    rho_vsat_b=d_nominal,
    mu_a=mu_nominal,
    mu_b=mu_nominal,
    mu_lsat_a=mu_nominal,
    mu_lsat_b=mu_nominal,
    mu_vsat_a=mu_nominal,
    mu_vsat_b=mu_nominal,
    x_abs_a=0,
    x_abs_b=0);
  SI.AbsolutePressure dp_fric_nominal=sum(
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_DP(
      IN_con,
      IN_var_nominal,
      m_flow_nominal,
      m_flow_small)) "pressure loss for nominal conditions";
initial equation
  dp_nominal = dp_fric_nominal + g_n*sum(dheights)*d_nominal;
equation
  for i in 1:nFM loop
    ds[i] = TRANSFORM.Math.spliceTanh(
      ds_a[i],
      ds_b[i],
      m_flows[i],
      m_flow_small);
    mus[i] = TRANSFORM.Math.spliceTanh(
      mus_a[i],
      mus_b[i],
      m_flows[i],
      m_flow_small);
  end for;
  if not useUpstreamScheme then
    // mean density and viscosity of the two neighbouring volumes in friction and
    // static head: no switch at zero flow, so no regularization band is needed
    if from_dp then
      for i in 1:nFM loop
        m_flows[i] = homotopy(actual=
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_MFLOW(
          IN_con[i],
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_IN_var(
            rho_a=0.5*(ds_a[i] + ds_b[i]),
            rho_b=0.5*(ds_a[i] + ds_b[i]),
            mu_a=0.5*(mus_a[i] + mus_b[i]),
            mu_b=0.5*(mus_a[i] + mus_b[i]),
            rho_lsat_a=0.5*(ds_lsat_a[i] + ds_lsat_b[i]),
            rho_lsat_b=0.5*(ds_lsat_a[i] + ds_lsat_b[i]),
            rho_vsat_a=0.5*(ds_vsat_a[i] + ds_vsat_b[i]),
            rho_vsat_b=0.5*(ds_vsat_a[i] + ds_vsat_b[i]),
            mu_lsat_a=0.5*(mus_lsat_a[i] + mus_lsat_b[i]),
            mu_lsat_b=0.5*(mus_lsat_a[i] + mus_lsat_b[i]),
            mu_vsat_a=0.5*(mus_vsat_a[i] + mus_vsat_b[i]),
            mu_vsat_b=0.5*(mus_vsat_a[i] + mus_vsat_b[i]),
            x_abs_a=0.5*(x_abs_a[i] + x_abs_b[i]),
            x_abs_b=0.5*(x_abs_a[i] + x_abs_b[i])),
          dps_fg[i] - g_n*dheights[i]*0.5*(ds_a[i] + ds_b[i]),
          dp_small/(nFM)), simplified=m_flow_nominal/(max(dp_fric_nominal, dp_small)/nFM)*(dps_fg[i] - g_n*
          dheights[i]*d_nominal));
      end for;
    else
      for i in 1:nFM loop
        dps_fg[i] = homotopy(actual=
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_DP(
          IN_con[i],
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_IN_var(
            rho_a=0.5*(ds_a[i] + ds_b[i]),
            rho_b=0.5*(ds_a[i] + ds_b[i]),
            mu_a=0.5*(mus_a[i] + mus_b[i]),
            mu_b=0.5*(mus_a[i] + mus_b[i]),
            rho_lsat_a=0.5*(ds_lsat_a[i] + ds_lsat_b[i]),
            rho_lsat_b=0.5*(ds_lsat_a[i] + ds_lsat_b[i]),
            rho_vsat_a=0.5*(ds_vsat_a[i] + ds_vsat_b[i]),
            rho_vsat_b=0.5*(ds_vsat_a[i] + ds_vsat_b[i]),
            mu_lsat_a=0.5*(mus_lsat_a[i] + mus_lsat_b[i]),
            mu_lsat_b=0.5*(mus_lsat_a[i] + mus_lsat_b[i]),
            mu_vsat_a=0.5*(mus_vsat_a[i] + mus_vsat_b[i]),
            mu_vsat_b=0.5*(mus_vsat_a[i] + mus_vsat_b[i]),
            x_abs_a=0.5*(x_abs_a[i] + x_abs_b[i]),
            x_abs_b=0.5*(x_abs_a[i] + x_abs_b[i])),
          m_flows[i],
          m_flow_small) + g_n*dheights[i]*0.5*(ds_a[i] + ds_b[i]), simplified=
          max(dp_fric_nominal, dp_small)/nFM/m_flow_nominal*m_flows[i] + g_n*dheights[i]*d_nominal);
      end for;
    end if;
  elseif continuousFlowReversal then
    // simple regularization: the density of the static head changes with the flow direction within m_flow_small. With the lighter
    // fluid below, the pressure drop falls there, as the upstream density demands (an unstable column). Do not take the functions
    // with static head for this case: they smooth over all flows whose friction is smaller than the difference of the two heads,
    // which gives slow flow that never reverses a wrong head and stops simulations.
    if from_dp then
      // and not dp_is_zero then
      m_flows =homotopy(actual=
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_MFLOW(
        IN_con,
        IN_var,
        dps_fg - {g_n*dheights[i]*(if use_d_nominal then d_nominal else ds[i]) for i in 1:nFM},
        dp_small/(nFM)), simplified=m_flow_nominal/(max(dp_fric_nominal, dp_small)/nFM)*(dps_fg - g_n*
        dheights*d_nominal));
    else
      dps_fg =homotopy(actual=
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_DP(
        IN_con,
        IN_var,
        m_flows,
        m_flow_small) + {g_n*dheights[i]*(if use_d_nominal then d_nominal else ds[i]) for i in 1:nFM}, simplified=
        max(dp_fric_nominal, dp_small)/nFM/m_flow_nominal*m_flows + g_n*dheights*d_nominal);
    end if;
  else
    // regularization for discontinuous flow reversal and static head
    if from_dp then
      // and not dp_is_zero then
      m_flows =homotopy(actual=
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_MFLOW_staticHead(
        IN_con,
        IN_var,
        dps_fg,
        dp_small/(nFM),
        g_n*dheights), simplified=m_flow_nominal/(max(dp_fric_nominal, dp_small)/nFM)*(dps_fg - g_n*
        dheights*d_nominal));
    else
      dps_fg =homotopy(actual=
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_DP_staticHead(
        IN_con,
        IN_var,
        m_flows,
        m_flow_small,
        g_n*dheights), simplified=max(dp_fric_nominal, dp_small)/nFM/m_flow_nominal*m_flows + g_n*
        dheights*d_nominal);
    end if;
  end if;
    annotation (Dialog(tab="Advanced", group="Nominal Conditions",enable=false),
              Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Gives the same results as <code>TwoPhase_Developed_2Region_NumStable</code>, by the functions for two-phase mixtures: the friction of the homogeneous model, with the viscosity <code>homogeneousViscosity</code>. Use that model in new work.</p><p>With <code>continuousFlowReversal = true</code> the density of the static head changes from one volume to the other within <code>m_flow_small</code>. With the lighter fluid below, the pressure drop falls across zero flow there, so that several flows can belong to one pressure drop. The default smooths this over all flows whose friction is smaller than the difference of the two heads, and gives them another static head than the upstream density.</p><p>By default (useUpstreamScheme = true) friction and static head use the properties of the upstream volume. With useUpstreamScheme = false they use the mean density and viscosity of the two neighbouring volumes, so the pressure drop stays smooth through zero flow; use it for natural circulation and for low or reversing flow with a static head. The name and description are those of Modelica.Fluid's pipe flow models, but here allowFlowReversal = false does not override it.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Models/DistributedPipe_1D/TwoPhase_Developed_2Region_NumStable_alternate.html\">Pressure drop in pipe models, boiling and condensing</a> (web page).</p>
</html>"));
end TwoPhase_Developed_2Region_NumStable_alternate;
