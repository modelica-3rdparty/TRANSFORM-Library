within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_4Region
  "User specified alpha | Two phase | 4 regions: liquid, boiling, post-CHF, vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_SinglePhaseLiquid={{
      lambdas_liquid[i]/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_liquid[i],
      Prs_liquid[i]) for j in 1:nSurfaces} for i in 1:nHT}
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
      inside=min(mediaProps[i].x_abs - x_dry[i, j] + dx_CHF, 1 - mediaProps[i].x_abs)))
                                                                       for j in 1:nSurfaces} for i in 1:nHT} "Coefficient of heat transfer in the post-CHF region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_SinglePhaseVapor={{
      lambdas_vapor[i]/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_vapor[i],
      Prs_vapor[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT,nSurfaces] L_char=transpose({dimensions for i in 1:
      nSurfaces}) "Characteristic dimension for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT,nSurfaces] lambda=transpose({mediaProps.lambda
      for i in 1:nSurfaces}) "Thermal conductivity for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlux q_CHF=5e5 "Heat flux used for the default of x_CHF"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim x_CHF[nHT]={noEvent(min(0.9, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF.Konkov_quality(
      mediaProps[i].p,
      m_flows[i]/crossAreas[i],
      dimensions[i],
      q_CHF))) for i in 1:nHT} "Steam quality at dryout, where boiling ends; a cooled wall stays wet up to 0.9"
    annotation (Dialog(group="Inputs"));
  parameter SItf.NonDim dx_CHF(min=0.001, max=0.5)=0.1 "Half width of the change at x_CHF, in steam quality"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_width[3]={0.02,0.02,0.02}
   "Half width of the change to boiling, in units of Var_smooth; only [1] has an effect"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_smooth[3]={-HT_width[1],0.98,0.96}
    "Value of Var_smooth at the middle of the change to boiling; only [1] has an effect"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real Var_smooth[nHT]={noEvent(if mediaProps[i].x_abs > 0 then mediaProps[i].alphaV else mediaProps[i].x_th) for i in 1:nHT}
    "Variable that decides between liquid and boiling: by default the thermodynamic quality below saturation, the void fraction above"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input SI.Temperature T_wall_max=1073
    "Limit of the medium's transport data: above it the Prandtl number of vapor at the wall stays constant"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  SItf.NonDim x_dry[nHT,nSurfaces] "Quality at the end of boiling, with the effect of a cooled wall";
  function prandtlNumber_vapor
    "Prandtl number of vapor at the wall temperature, from saturation up to 1 K above it, smooth in between"
    extends TRANSFORM.Icons.Function;
    input SI.Pressure p "Pressure";
    input SI.Temperature T "Wall temperature";
    input SI.Temperature T_sat "Saturation temperature";
    input SI.Temperature T_max "Highest temperature used";
    input SI.PrandtlNumber Pr_sat "Prandtl number of saturated vapor";
    input Real inside "Distance of the quality from the ends of the post-CHF region; outside (<= 0) the result has no effect and is Pr_sat";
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
initial equation
  assert(max(abs(HT_smooth[2:3] - {0.98, 0.96})) < 1e-6 and max(abs(HT_width[2:3] - {0.02, 0.02})) < 1e-6,
    "HT_smooth[2:3] and HT_width[2:3] no longer have an effect: set the end of boiling with x_CHF and dx_CHF, in steam quality.",
    level=AssertionLevel.warning);
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      // Vapor that condenses on a colder wall keeps it wet: no dryout
      x_dry[i, j] = noEvent(max(dx_CHF, TRANSFORM.Math.spliceTanh(
        max(0.9, x_CHF[i]),
        x_CHF[i],
        Ts_fluid[i] - Ts_wall[i, j] - 1,
        deltax=1)));
      alphas_1[i, j] =TRANSFORM.Math.spliceTanh(
        alphas_NucleateBoiling[i, j],
        alphas_SinglePhaseLiquid[i, j],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]);
      alphas_2[i, j] =
        TRANSFORM.Math.spliceTanh(
        alphas_PostCHF[i, j],
        alphas_1[i, j],
        mediaProps[i].x_abs - x_dry[i, j],
        deltax=dx_CHF);
      alphas[i, j] =TRANSFORM.Math.spliceTanh(
        alphas_SinglePhaseVapor[i, j],
        alphas_2[i, j],
        mediaProps[i].x_abs - 0.95,
        deltax=0.05);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Alphas_TwoPhase_3Region</code>, with a post-CHF coefficient for the fluid between boiling and vapor. What is said there about liquid below saturation and the start of boiling holds here too.</p>
<h4>Use</h4>
<ul>
<li>The change to the post-CHF coefficient is at the steam quality <code>x_CHF</code>, with the default and the limits given there, also for a cooled wall. The change to vapor is at a quality of 0.95, within 0.05.</li>
<li>The correlation of the post-CHF coefficient is for 34 to 215 bar. Below that range it is an extrapolation, and below about 10 bar one of its factors is held: set <code>alphas_PostCHF</code> there.</li>
<li>Only the first elements of <code>HT_smooth</code> and <code>HT_width</code> have an effect. The others are kept so that models still translate, and go in 2.0.0.</li>
</ul>
</html>"));
end Alphas_TwoPhase_4Region;
