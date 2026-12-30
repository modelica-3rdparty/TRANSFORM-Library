within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_5Region
  "User specified alpha | Two phase | 5 regions: laminar and turbulent liquid, boiling, laminar and turbulent vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseLiquid_lam=
     {{lambdas_liquid[i]/dimensions[i]*4.36 for j in 1:nSurfaces} for i in 1:nHT}
    "Laminar coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alpha_SinglePhaseLiquid_turb={{lambdas_liquid[i]/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_liquid[i],
      Prs_liquid[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Turbulent coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_TwoPhaseSaturated={{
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
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_PostCHF={{alpha_film(
      D_hyd=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediaProps[i].x_abs,
      p=mediaProps[i].p,
      T_wall=Ts_wall[i, j],
      T_sat=mediaProps[i].sat.Tsat,
      rho_lsat=mediaProps[i].rho_lsat,
      rho_vsat=mediaProps[i].rho_vsat,
      mu_vsat=mediaProps[i].mu_vsat,
      lambda_vsat=mediaProps[i].lambda_vsat,
      cp_vsat=mediaProps[i].cp_vsat,
      h_lsat=mediaProps[i].h_lsat,
      h_vsat=mediaProps[i].h_vsat,
      T_max=T_wall_max,
      // The last part: from 2 K below saturation on, condensation acts alone, up to 0.96 of the critical pressure
      inside=min({mediaProps[i].x_abs - x_dry[i] + dx_CHF,1 + 0.2*drops[i, j] - x_vapor[i],
          max(Ts_wall[i, j] - mediaProps[i].sat.Tsat + 2, mediaProps[i].p/Medium.fluidConstants[1].criticalPressure - 0.96)})) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer after dryout, up to a quality of 1.2 where drops are left, else 1"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_Condensation={{
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation(
      D=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediaProps[i].x_abs,
      p_reduced=mediaProps[i].p/Medium.fluidConstants[1].criticalPressure,
      mu_fsat=mediaProps[i].mu_lsat,
      lambda_fsat=mediaProps[i].lambda_lsat,
      cp_fsat=mediaProps[i].cp_lsat) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer of vapor that condenses on a wall colder than saturation, for T_sat - T_wall"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseVapor_lam=
      {{lambdas_vapor[i]/dimensions[i]*4.36 for j in 1:nSurfaces} for i in 1:nHT}
    "Laminar coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseVapor_turb=
     {{lambdas_vapor[i]/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_vapor[i],
      Prs_vapor[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Turbulent coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT,nSurfaces] L_char=transpose({dimensions for i in 1:nSurfaces})
    "Characteristic dimension for calculation of Nu"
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
      q_CHF))) for i in 1:nHT} "Steam quality at dryout, where boiling ends"
    annotation (Dialog(group="Inputs"));
  parameter SItf.NonDim dx_CHF(min=0.001, max=0.5)=0.1 "Half width of the change at x_CHF, in steam quality"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_width[2]={0.02,0.02}
   "Half width of the change to boiling, in units of Var_smooth; only [1] has an effect"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_smooth[2]={-HT_width[1],0.9}
   "Value of Var_smooth at the middle of the change to boiling; only [1] has an effect"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real Var_smooth[nHT]={noEvent(if mediaProps[i].x_abs > 0 then mediaProps[i].alphaV else mediaProps[i].x_th) for i in 1:nHT}
    "Variable that decides between liquid and boiling: by default the thermodynamic quality below saturation, the void fraction above"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  // Only the two ends: the lowest of all segments would link each segment to every other, which makes a solver step dearer the more segments there are
  input SItf.NonDim x_low=noEvent(min(mediaProps[1].x_th, mediaProps[nHT].x_th))
    "Lower thermodynamic quality of the two ends of the pipe: above about 0.95 its vapor counts as free of drops. Give 0 where the steam comes from boiling elsewhere"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input SI.Temperature T_wall_max=1073
    "Highest wall temperature at which properties of the medium are used after dryout"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  SItf.NonDim x_dry[nHT] "Quality at the end of boiling";
  SItf.NonDim drops[nHT,nSurfaces] "1 where drops are left in the vapor beyond a quality of 1, else 0";
  SItf.NonDim x_vapor[nHT] "Thermodynamic quality; above the critical pressure all is vapor";
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alphas_warm "Coefficient at a wall that is not colder than saturation";
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_dry "Coefficient after dryout and the change to that of vapor";
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhase_Liquid;
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhase_Vapor;
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated;
initial equation
  assert(abs(HT_smooth[2] - 0.9) < 1e-6 and abs(HT_width[2] - 0.02) < 1e-6,
    "HT_smooth[2] and HT_width[2] no longer have an effect: set the end of boiling with x_CHF and dx_CHF, in steam quality.",
    level=AssertionLevel.warning);
equation
  for i in 1:nHT loop
    x_vapor[i] = noEvent(if mediaProps[i].p < Medium.fluidConstants[1].criticalPressure then mediaProps[i].x_th else 2);
    // Boiling has ended at a quality of 1, whatever x_CHF and dx_CHF are (a kink in x_dry, like the limit 0.9 of the default)
    x_dry[i] = noEvent(min(1 - dx_CHF, max(dx_CHF, x_CHF[i])));
    for j in 1:nSurfaces loop
      // Behind boiling, next to a hotter wall, the vapor is hotter than at equilibrium and drops are left in it, beyond a quality of 1. Vapor that cools down or that enters the pipe dry has none
      drops[i, j] = TRANSFORM.Math.spliceTanh(
        1,
        0,
        0.95 - x_low,
        deltax=0.05)*TRANSFORM.Math.spliceTanh(
        1,
        0,
        Ts_wall[i, j] - Ts_fluid[i] + 1,
        deltax=1);
    alpha_SinglePhase_Liquid[i,j] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhaseLiquid_turb[i,j],
      alpha_SinglePhaseLiquid_lam[i,j],
      Res_liquid[i] - Re_center,
      Re_width);
    alpha_SinglePhase_Vapor[i,j] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhaseVapor_turb[i,j],
      alpha_SinglePhaseVapor_lam[i,j],
      Res_vapor[i] - Re_center,
      Re_width);
    // Without flow the boiling coefficient can go to 0: at least the laminar one of the liquid
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i,j] =
        TRANSFORM.Math.spliceTanh(
        noEvent(max(alpha_TwoPhaseSaturated[i, j], alpha_SinglePhaseLiquid_lam[i, j])),
        alpha_SinglePhase_Liquid[i, j],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]);
    // Without flow the coefficient after dryout goes to 0: at least the laminar one of the vapor
      alpha_dry[i, j] = TRANSFORM.Math.spliceTanh(
        alpha_SinglePhase_Vapor[i, j],
        noEvent(max(alphas_PostCHF[i, j], alpha_SinglePhaseVapor_lam[i, j])),
        x_vapor[i] - (0.95 + 0.15*drops[i, j]),
        deltax=0.05 + 0.05*drops[i, j]);
      alphas_warm[i, j] = TRANSFORM.Math.spliceTanh(
        alpha_dry[i, j],
        alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j],
        mediaProps[i].x_abs - x_dry[i],
        deltax=dx_CHF);
      // A wall colder than saturation is wet by condensation, whatever the quality of the vapor is
      alphas[i, j] = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_CondensingWall(
        alpha=alphas_warm[i, j],
        alpha_condensation=TRANSFORM.Math.spliceTanh(
          noEvent(max({alphas_Condensation[i, j], alpha_SinglePhaseLiquid_lam[i, j], 4.36*mediaProps[i].lambda_lsat/dimensions[i]})),
          alpha_SinglePhase_Liquid[i, j],
          Var_smooth[i] - HT_smooth[1],
          deltax=HT_width[1]),
        alpha_vapor=alpha_SinglePhase_Vapor[i, j],
        T_fluid=Ts_fluid[i],
        T_sat=mediaProps[i].sat.Tsat,
        T_wall=Ts_wall[i, j],
        p_reduced=mediaProps[i].p/Medium.fluidConstants[1].criticalPressure);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Alphas_TwoPhase_3Region</code>, with a laminar and a turbulent coefficient for both liquid and vapor, so heat still flows between wall and fluid when the flow stops. The coefficients of boiling and of condensation are at least the laminar one of the liquid; for condensation at least that of saturated liquid. What is said there about liquid below saturation, dryout, a wall colder than saturation, the coefficient after dryout and Chen's correlation holds here too.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_5Region.html\">Wall heat transfer of a boiling fluid in pipes</a> (web page).</p>
</html>"));
end Alphas_TwoPhase_5Region;
