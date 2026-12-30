within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
model Alphas_TwoPhase_5Region "User specified alpha | Two phase | 5 regions: laminar and turbulent liquid, boiling, laminar and turbulent vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseLiquid_lam=
      lambdas_liquid ./ dimensions .* fill(4.36,nHT) "Laminar coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseLiquid_turb=
      lambdas_liquid ./ dimensions .*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_liquid,
      Prs_liquid) "Turbulent coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_TwoPhaseSaturated={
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
      Delta_Tsat=Ts_wall[i] - mediaProps[i].sat.Tsat,
      Delta_psat=Medium.saturationPressure(Ts_wall[i]) - mediaProps[i].p) for i in
          1:nHT} "Coefficient of heat transfer in the boiling region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alphas_PostCHF={alpha_film(
      D_hyd=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediaProps[i].x_abs,
      p=mediaProps[i].p,
      T_wall=Ts_wall[i],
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
      inside=min({mediaProps[i].x_abs - x_dry[i] + dx_CHF,1 + 0.2*drops[i] - x_vapor[i],
          max(Ts_wall[i] - mediaProps[i].sat.Tsat + 2, mediaProps[i].p/Medium.fluidConstants[1].criticalPressure - 0.96)})) for i in 1:nHT}
    "Coefficient of heat transfer after dryout, up to a quality of 1.2 where drops are left, else 1"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alphas_Condensation={
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation(
      D=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediaProps[i].x_abs,
      p_reduced=mediaProps[i].p/Medium.fluidConstants[1].criticalPressure,
      mu_fsat=mediaProps[i].mu_lsat,
      lambda_fsat=mediaProps[i].lambda_lsat,
      cp_fsat=mediaProps[i].cp_lsat) for i in 1:nHT}
    "Coefficient of heat transfer of vapor that condenses on a wall colder than saturation, for T_sat - T_wall"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseVapor_lam=lambdas_vapor
       ./ dimensions .* fill(4.36,nHT) "Laminar coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseVapor_turb=
      lambdas_vapor ./ dimensions .*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_vapor,
      Prs_vapor) "Turbulent coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT] L_char=dimensions
    "Characteristic dimension for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT] lambda=mediaProps.lambda
    "Thermal conductivity for calculation of Nu"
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
  input Real HT_width[3]={0.02,0.02,0.02}
   "Half width of the change to boiling, in units of Var_smooth; only [1] has an effect"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_smooth[3]={-HT_width[1],0.5,0.9}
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
  SItf.NonDim drops[nHT] "1 where drops are left in the vapor beyond a quality of 1, else 0";
  SItf.NonDim x_vapor[nHT] "Thermodynamic quality; above the critical pressure all is vapor";
  SI.CoefficientOfHeatTransfer[nHT] alphas_warm "Coefficient at a wall that is not colder than saturation";
  SI.CoefficientOfHeatTransfer[nHT] alpha_dry "Coefficient after dryout and the change to that of vapor";
  SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhase_Liquid;
  SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhase_Vapor;
  SI.CoefficientOfHeatTransfer[nHT]
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated;
initial equation
  assert(max(abs(HT_smooth[2:3] - {0.5, 0.9})) < 1e-6 and max(abs(HT_width[2:3] - {0.02, 0.02})) < 1e-6,
    "HT_smooth[2:3] and HT_width[2:3] no longer have an effect: set the end of boiling with x_CHF and dx_CHF, in steam quality.",
    level=AssertionLevel.warning);
equation
  for i in 1:nHT loop
    x_vapor[i] = noEvent(if mediaProps[i].p < Medium.fluidConstants[1].criticalPressure then mediaProps[i].x_th else 2);
    // Boiling has ended at a quality of 1, whatever x_CHF and dx_CHF are (a kink in x_dry, like the limit 0.9 of the default)
    x_dry[i] = noEvent(min(1 - dx_CHF, max(dx_CHF, x_CHF[i])));
    // Behind boiling, next to a hotter wall, the vapor is hotter than at equilibrium and drops are left in it, beyond a quality of 1. Vapor that cools down or that enters the pipe dry has none
    drops[i] = TRANSFORM.Math.spliceTanh(
        1,
        0,
        0.95 - x_low,
        deltax=0.05)*TRANSFORM.Math.spliceTanh(
        1,
        0,
        Ts_wall[i] - Ts_fluid[i] + 1,
        deltax=1);
    alpha_SinglePhase_Liquid[i] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhaseLiquid_turb[i],
      alpha_SinglePhaseLiquid_lam[i],
      Res_liquid[i] - Re_center,
      Re_width);
    alpha_SinglePhase_Vapor[i] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhaseVapor_turb[i],
      alpha_SinglePhaseVapor_lam[i],
      Res_vapor[i] - Re_center,
      Re_width);
    // Without flow the boiling coefficient can go to 0: at least the laminar one of the liquid
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i] =TRANSFORM.Math.spliceTanh(
      noEvent(max(alpha_TwoPhaseSaturated[i], alpha_SinglePhaseLiquid_lam[i])),
      alpha_SinglePhase_Liquid[i],
      Var_smooth[i] - HT_smooth[1],
      deltax=HT_width[1]);
    // Without flow the coefficient after dryout goes to 0: at least the laminar one of the vapor
    alpha_dry[i] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhase_Vapor[i],
      noEvent(max(alphas_PostCHF[i], alpha_SinglePhaseVapor_lam[i])),
      x_vapor[i] - (0.95 + 0.15*drops[i]),
      deltax=0.05 + 0.05*drops[i]);
    alphas_warm[i] = TRANSFORM.Math.spliceTanh(
      alpha_dry[i],
      alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i],
      mediaProps[i].x_abs - x_dry[i],
      deltax=dx_CHF);
    // A wall colder than saturation is wet by condensation, whatever the quality of the vapor is
    alphas[i] = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_CondensingWall(
      alpha=alphas_warm[i],
      alpha_condensation=TRANSFORM.Math.spliceTanh(
        noEvent(max({alphas_Condensation[i], alpha_SinglePhaseLiquid_lam[i], 4.36*mediaProps[i].lambda_lsat/dimensions[i]})),
        alpha_SinglePhase_Liquid[i],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]),
      alpha_vapor=alpha_SinglePhase_Vapor[i],
      T_fluid=Ts_fluid[i],
      T_sat=mediaProps[i].sat.Tsat,
      T_wall=Ts_wall[i],
      p_reduced=mediaProps[i].p/Medium.fluidConstants[1].criticalPressure);
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer for a fluid that boils along a pipe with one wall surface: a laminar and a turbulent coefficient for both liquid and vapor and one for boiling, with a smooth change from one to the next. Heat still flows when the flow stops.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Boiling ends at the steam quality <code>x_CHF</code>, within <code>dx_CHF</code>. The default is for water in tubes at a heat flux of <code>q_CHF</code>; the heat flux of the segment does not act on it.</li>
<li>After dryout <code>alphas_PostCHF</code> acts. In a pipe where steam becomes dry, it changes to the vapor coefficient from a quality of 1 to 1.2: the vapor next to a hot wall is hotter than at equilibrium, so it still carries droplets there. A pipe that contains only dry steam has the vapor coefficient.</li>
<li>On a wall colder than saturation vapor condenses, whatever its quality is, and the wall does not dry out. There <code>alphas_Condensation</code> acts, by default <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation\">alpha_Shah_Condensation</a>, for pure vapor in tubes (water up to about 97 bar). The change takes place while the wall is 0 to 2 K colder than saturation. Superheated vapor gives its own part of the heat with the vapor coefficient.</li>
<li>The other limits are those of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_5Region\">the model of the same kind for several surfaces</a>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D/Alphas_TwoPhase_5Region.html\">Wall heat transfer of a boiling fluid in pipes</a> (web page).</p>
</html>"));
end Alphas_TwoPhase_5Region;
