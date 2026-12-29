within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_3Region
  "User specified alpha | Two phase | 3 regions: liquid, boiling, vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseLiquid={{
      lambdas_liquid[i]/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res_liquid[i],
      Prs_liquid[i]) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer in the liquid region"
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
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseVapor={{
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
      alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j] =
        TRANSFORM.Math.spliceTanh(
        alpha_TwoPhaseSaturated[i, j],
        alpha_SinglePhaseLiquid[i, j],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]);
      alpha_dry[i, j] = TRANSFORM.Math.spliceTanh(
        alpha_SinglePhaseVapor[i, j],
        alphas_PostCHF[i, j],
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
          alphas_Condensation[i, j],
          alpha_SinglePhaseLiquid[i, j],
          Var_smooth[i] - HT_smooth[1],
          deltax=HT_width[1]),
        alpha_vapor=alpha_SinglePhaseVapor[i, j],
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
<p>Heat transfer for a fluid that boils along the pipe. Each segment has a liquid, a boiling and a vapor coefficient, with a smooth change from one to the next: the thermodynamic quality of the bulk fluid decides from liquid to boiling, its steam quality from boiling to vapor.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Boiling ends at the steam quality <code>x_CHF</code>, where the film on the wall dries out. The default is <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF.Konkov_quality\">Konkov_quality</a> for a heat flux <code>q_CHF</code> of 500 kW/m2, at most 0.9. It is made for water in tubes: for a rod bundle or another fluid set <code>x_CHF</code>, for example with <code>EPRI_quality</code>.</li>
<li>The heat flux of the segment does not act on <code>x_CHF</code>, and departure from nucleate boiling at low quality is not covered. <code>Alphas_TwoPhase_3Region_CHFtransition</code> has a limit for the heat flux.</li>
<li>On a wall colder than saturation vapor condenses, whatever its quality is, and the wall does not dry out. There <code>alphas_Condensation</code> acts, by default <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation\">alpha_Shah_Condensation</a>, for pure vapor in tubes (water up to about 97 bar). The change takes place while the wall is 0 to 2 K colder than saturation. Superheated vapor gives its own part of the heat with the vapor coefficient.</li>
<li>After dryout <code>alphas_PostCHF</code> acts. In a pipe where steam becomes dry, it changes to the vapor coefficient from a quality of 1 to 1.2: the vapor next to a hot wall is hotter than at equilibrium, so it still carries droplets there. A pipe that contains only dry steam has the vapor coefficient. The default is <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme\">alpha_GroeneveldDelorme</a>, for vapor hotter than saturation with droplets in it. It is made for water; close behind the place of dryout the real coefficient is higher.</li>
<li>The liquid and the vapor coefficient are turbulent at every Reynolds number and go to zero with the flow. Use <code>Alphas_TwoPhase_5Region</code> where the flow is laminar or can stop.</li>
<li>Liquid with a thermodynamic quality of -0.04 to 0 gets a part of the boiling coefficient, more the closer it is to saturation: half of it at -0.02 and all of it from 0 on. This stands for the first boiling at a hot wall and keeps the solver from a jump at low pressure; it is not a correlation for subcooled boiling. The driving temperature is still that of the fluid. Colder liquid has the liquid coefficient, also at a wall above saturation, which is then calculated too hot.</li>
<li>The boiling coefficient is based on Chen's correlation, whose range is on the page of <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow\">alpha_Chen_TubeFlow</a>. For other cases, set <code>alpha_TwoPhaseSaturated</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>HT_smooth[1]</code> is the middle of the change from liquid to boiling and <code>HT_width[1]</code> its half width, both in units of <code>Var_smooth</code>: the thermodynamic quality below 0, the void fraction above. With the default <code>-HT_width[1]</code> the change ends where the first vapor forms, so a <code>HT_width[1]</code> of your own moves only its beginning. With <code>HT_smooth[1]</code> = 0 it goes from a quality of <code>-HT_width[1]</code> to a void fraction of <code>HT_width[1]</code>, and from <code>HT_width[1]</code> on all liquid below saturation has the liquid coefficient. A change that takes place in the void fraction is steep at low pressure and can stop the solver.</li>
<li><code>dx_CHF</code> is the half width of the change at <code>x_CHF</code>. Keep it above 0 and at most 0.5; a narrow one makes a moving dryout front costly.</li>
<li><code>x_CHF</code> acts as at most <code>1 - dx_CHF</code>, so that boiling has ended at a quality of 1.</li>
<li><code>x_low</code> decides whether droplets can be left. By default it is the lower quality of the first and the last segment; from 0.9 to 1 the pipe changes from wet to dry. Set it to 0 where the steam comes from boiling that these two do not show: behind another component, in a pipe wet only in the middle, or with one or very few segments. Otherwise the wall comes out too cold there.</li>
<li>A coefficient of your own for vapor acts from a quality of 1 on. For the range after dryout set <code>alphas_PostCHF</code> too. At a wall colder than saturation your own boiling coefficient does not act: set <code>alphas_Condensation</code>. A coefficient for liquid also acts at the start of boiling if you change <code>HT_smooth</code>: use <code>Res_liquid</code>, <code>Prs_liquid</code> and <code>lambdas_liquid</code>. <code>Res</code> and <code>Prs</code> of a mixture are not those of a real one.</li>
<li>Only the first elements of <code>HT_smooth</code> and <code>HT_width</code> have an effect. The others are kept so that models still translate, and go in 2.0.0.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_3Region.html\">Wall heat transfer of a boiling fluid in pipes</a> (web page).</p>
</html>"));
end Alphas_TwoPhase_3Region;
