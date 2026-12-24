within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_4Region
  "User specified alpha | Two phase | 4 regions: liquid, boiling, post-CHF, vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_SinglePhaseLiquid={{
      mediaProps[i].lambda/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res[i],
      Prs[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alphas_NucleateBoiling[nHT,nSurfaces]={{
      HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow(
      D=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediaProps[i].x_abs,
      rho_fsat=mediaProps[i].rho_lsat,
      mu_fsat=mediaProps[i].mu_lsat,
      lambda_fsat=mediaProps[i].lambda_lsat,
      cp_fsat=mediaProps[i].cp_lsat,
      sigma=mediaProps[i].sigma,
      rho_gsat=mediaProps[i].rho_vsat,
      mu_gsat=mediaProps[i].mu_vsat,
      h_fg=mediaProps[i].h_lv,
      Delta_Tsat=Ts_wall[i, j] - mediaProps[i].sat.Tsat,
      Delta_psat=Medium.saturationPressure(Ts_wall[i, j]) - mediaProps[i].p)
      for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer in the boiling region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alphas_PostCHF[nHT,nSurfaces]={{TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D_hyd=dimensions[i],
    crossArea=crossAreas[i],
    m_flow=m_flows[i],
    x_abs=mediaProps[i].x_abs,
    mu_vsat=mediaProps[i].mu_vsat,
    rho_lsat=mediaProps[i].rho_lsat,
    rho_vsat=mediaProps[i].rho_vsat,
    lambda_vsat=mediaProps[i].lambda_vsat,
    Pr_vw=prandtlNumber_vapor(
      p=mediaProps[i].p,
      T=Ts_wall[i, j],
      T_sat=mediaProps[i].sat.Tsat,
      T_max=T_wall_max,
      Pr_sat=mediaProps[i].mu_vsat*mediaProps[i].cp_vsat/mediaProps[i].lambda_vsat,
      inside=min(Var_smooth[i] - HT_smooth[3] + HT_width[3], HT_smooth[2] + HT_width[2] - Var_smooth[i])))
                                                                       for j in 1:nSurfaces} for i in 1:nHT} "Coefficient of heat transfer in the post-CHF region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_SinglePhaseVapor={{
      mediaProps[i].lambda/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res[i],
      Prs[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT,nSurfaces] L_char=transpose({dimensions for i in 1:
      nSurfaces}) "Characteristic dimension for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT,nSurfaces] lambda=transpose({mediaProps.lambda
      for i in 1:nSurfaces}) "Thermal conductivity for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input Real HT_width[3]={0.02,0.02,0.02}
   "Half width of the changes to boiling, vapor and post-CHF, in units of Var_smooth"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_smooth[3]={0,0.98,0.96}
    "Value of Var_smooth at the change to boiling, to vapor and to post-CHF"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real Var_smooth[nHT]=mediaProps.alphaV
    "Variable that decides the region"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input SI.Temperature T_wall_max=1073
    "Limit of the medium's transport data: above it the Prandtl number of vapor at the wall stays constant"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  function prandtlNumber_vapor
    "Prandtl number of vapor at the wall temperature, from saturation up to 1 K above it, smooth in between"
    extends TRANSFORM.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Wall temperature";
    input SI.Temperature T_sat "Saturation temperature";
    input SI.Temperature T_max "Highest temperature used";
    input SI.PrandtlNumber Pr_sat "Prandtl number of saturated vapor";
    input Real inside "Distance of Var_smooth from the ends of the post-CHF region; outside (<= 0) the result has no effect and is Pr_sat";
    output SI.PrandtlNumber Pr "Prandtl number";
  protected
    Real s "0 at 1.01 K and 1 at 2 K above saturation";
  algorithm
    // Media do not give a state for a pressure and a temperature close to saturation, and none outside their range:
    // it is calculated only where it is used, more than 1 K above saturation.
    s := (min(T, T_max) - T_sat - 1.01)/0.99;
    if inside > 0 and s > 0 then
      Pr := Medium.prandtlNumber(Medium.setState_pTX(p, min(T, T_max), Medium.X_default));
      if s < 1 then
        Pr := Pr_sat + s^2*(3 - 2*s)*(Pr - Pr_sat);
      end if;
    else
      Pr := Pr_sat;
    end if;
    annotation (Inline=false, LateInline=false);
  end prandtlNumber_vapor;
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alphas_1;
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alphas_2;
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      alphas_1[i, j] =TRANSFORM.Math.spliceTanh(
        alphas_NucleateBoiling[i, j],
        alphas_SinglePhaseLiquid[i, j],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]);
      alphas_2[i, j] =
        TRANSFORM.Math.spliceTanh(
        alphas_PostCHF[i, j],
        alphas_1[i, j],
        Var_smooth[i] - HT_smooth[3],
        deltax=HT_width[3]);
      alphas[i, j] =TRANSFORM.Math.spliceTanh(
        alphas_SinglePhaseVapor[i, j],
        alphas_2[i, j],
        Var_smooth[i] - HT_smooth[2],
        deltax=HT_width[2]);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Alphas_TwoPhase_3Region</code>, with a post-CHF coefficient for the fluid between boiling and vapor.</p>
<h4>Use</h4>
<ul>
<li>The change to the post-CHF coefficient happens at a given void fraction, <code>HT_smooth[3]</code>, not at a critical heat flux.</li>
<li>The change to vapor is at <code>HT_smooth[2]</code>. The post-CHF coefficient acts only between the two, so <code>HT_smooth[2]</code> has to be the larger value.</li>
<li>The correlation of the post-CHF coefficient is for 34 to 215 bar. Below that range it is an extrapolation, and below about 10 bar one of its factors is held: set <code>alphas_PostCHF</code> there.</li>
</ul>
</html>"));
end Alphas_TwoPhase_4Region;
