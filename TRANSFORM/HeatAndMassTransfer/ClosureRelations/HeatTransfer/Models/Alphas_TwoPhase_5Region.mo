within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model Alphas_TwoPhase_5Region "User specified alpha | Two phase | 5 regions: laminar and turbulent liquid, boiling, laminar and turbulent vapor"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialTwoPhase(
    x_film={x_dry[i] - dx_CHF for i in 1:nHT});
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseLiquid_lam=
      mediums_film.lambda ./ dimensions .*
      Functions.SinglePhase.InternalFlow.Nu_Laminar_Local_Developed_Circular(
      Res_film,
      Prs_film,
      xs,
      dimensions,
      true) "Laminar coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseLiquid_turb=
      mediums_film.lambda ./ dimensions .*
      Functions.SinglePhase.InternalFlow.Nu_Turbulent_Local_Developed(
      Res_film,
      Prs_film,
      xs,
      dimensions,
      roughnesses) "Turbulent coefficient of heat transfer in the liquid region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_TwoPhaseSaturated={
      Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow(
      D=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediums[i].x_abs,
      rho_fsat=mediums[i].rho_lsat,
      mu_fsat=mediums[i].mu_lsat,
      lambda_fsat=mediums[i].lambda_lsat,
      cp_fsat=mediums[i].cp_lsat,
      sigma=mediums[i].sigma,
      rho_gsat=mediums[i].rho_vsat,
      mu_gsat=mediums[i].mu_vsat,
      h_fg=mediums[i].h_lv,
      Delta_Tsat=Ts_wall[i] - mediums[i].sat.Tsat,
      Delta_psat=Medium.saturationPressure(Ts_wall[i]) - mediums[i].p) for i in
          1:nHT} "Coefficient of heat transfer in the boiling region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alphas_PostCHF={alpha_film(
      D_hyd=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediums[i].x_abs,
      p=mediums[i].p,
      T_wall=Ts_wall[i],
      T_sat=mediums[i].sat.Tsat,
      rho_lsat=mediums[i].rho_lsat,
      rho_vsat=mediums[i].rho_vsat,
      mu_vsat=mediums[i].mu_vsat,
      lambda_vsat=mediums[i].lambda_vsat,
      cp_vsat=mediums[i].cp_vsat,
      h_lsat=mediums[i].h_lsat,
      h_vsat=mediums[i].h_vsat,
      T_max=T_wall_max,
      // The last part: from 2 K below saturation on, condensation acts alone, up to 0.96 of the critical pressure
      inside=min({mediums[i].x_abs - x_dry[i] + dx_CHF,1 + 0.2*drops[i] - x_vapor[i],
          max(Ts_wall[i] - mediums[i].sat.Tsat + 2, mediums[i].p/Medium.fluidConstants[1].criticalPressure - 0.96)})) for i in 1:nHT}
    "Coefficient of heat transfer after dryout, up to a quality of 1.2 where drops are left, else 1"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alphas_Condensation={
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation(
      D=dimensions[i],
      G=m_flows[i]/crossAreas[i],
      x=mediums[i].x_abs,
      p_reduced=mediums[i].p/Medium.fluidConstants[1].criticalPressure,
      mu_fsat=mediums[i].mu_lsat,
      lambda_fsat=mediums[i].lambda_lsat,
      cp_fsat=mediums[i].cp_lsat) for i in 1:nHT}
    "Coefficient of heat transfer of vapor that condenses on a wall colder than saturation, for T_sat - T_wall"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseVapor_lam=
      mediums_film.lambda ./ dimensions .*
      Functions.SinglePhase.InternalFlow.Nu_Laminar_Local_Developed_Circular(
      Res_vapor,
      Prs_film,
      xs,
      dimensions,
      true) "Laminar coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhaseVapor_turb=
      mediums_film.lambda ./ dimensions .*
      Functions.SinglePhase.InternalFlow.Nu_Turbulent_Local_Developed(
      Res_vapor,
      Prs_film,
      xs,
      dimensions,
      roughnesses) "Turbulent coefficient of heat transfer in the vapor region"
    annotation (Dialog(group="Inputs"));
  input SI.Length[nHT] L_char=dimensions
    "Characteristic dimension for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT] lambda=mediums_film.lambda
    "Thermal conductivity for calculation of Nu"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlux q_CHF=5e5 "Heat flux used for the default of x_CHF"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim x_CHF=noEvent(min(0.9, min(xs_CHF)))
    "Steam quality at dryout, where boiling ends, the lowest of the segments"
    annotation (Dialog(group="Inputs"));
  parameter SItf.NonDim dx_CHF(min=0.001, max=0.5)=0.1 "Half width of the change at x_CHF, in steam quality"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  SI.ReynoldsNumber Res_vapor[nHT]={Res_film[i]*noEvent(if mediums[i].x_abs < 1 then mediums[i].x_abs + (1 - mediums[i].x_abs)*
      mediums[i].rho_vsat/mediums[i].rho_lsat else 1) for i in 1:nHT}
    "Reynolds number of the vapor film, below saturated vapor at the velocity of the mixture";
  // Only the two ends: the lowest of all segments would link each segment to every other, which makes a solver step dearer the more segments there are
  input SItf.NonDim x_low=noEvent(min(mediums[1].x_th, mediums[nHT].x_th))
    "Lower thermodynamic quality of the two ends of the pipe: above about 0.95 its vapor counts as free of drops. Give 0 where the steam comes from boiling elsewhere"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input SI.Temperature T_wall_max=1073
    "Highest wall temperature at which properties of the medium are used after dryout"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  function alpha_film=TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme (redeclare package Medium = Medium)
    "Heat transfer coefficient after dryout";
  SI.CoefficientOfHeatTransfer[nHT] alpha_dry "Coefficient after dryout and the change to that of vapor";
  SItf.NonDim xs_CHF[nHT]={Functions.TwoPhase.CHF.Konkov_quality(
      mediums[i].p,
      m_flows[i]/crossAreas[i],
      dimensions[i],
      q_CHF) for i in 1:nHT} "Quality at dryout of each segment, for the default of x_CHF";
  SItf.NonDim x_dry[nHT] "Quality at the end of boiling";
  SItf.NonDim drops[nHT] "1 where drops are left in the vapor beyond a quality of 1, else 0";
  SItf.NonDim x_vapor[nHT] "Thermodynamic quality; above the critical pressure all is vapor";
  SI.CoefficientOfHeatTransfer[nHT] alphas_warm "Coefficient at a wall that is not colder than saturation";
  SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhase_Liquid;
  SI.CoefficientOfHeatTransfer[nHT] alpha_SinglePhase_Vapor;
  SI.CoefficientOfHeatTransfer[nHT]
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated;
equation
  for i in 1:nHT loop
    x_vapor[i] = noEvent(if mediums[i].p < Medium.fluidConstants[1].criticalPressure then mediums[i].x_th else 2);
    // Boiling has ended at a quality of 1, whatever x_CHF and dx_CHF are (a kink in x_dry, like the limit 0.9 of the default)
    x_dry[i] = noEvent(min(1 - dx_CHF, max(dx_CHF + 0.02, x_CHF)));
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
      Res_film[i] - Re_center,
      Re_width);
    alpha_SinglePhase_Vapor[i] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhaseVapor_turb[i],
      alpha_SinglePhaseVapor_lam[i],
      Res_vapor[i] - Re_center,
      Re_width);
    // Without flow the boiling coefficient can go to 0: at least the laminar one of the liquid
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i] =
      TRANSFORM.Math.spliceTanh(
      noEvent(max(alpha_TwoPhaseSaturated[i], alpha_SinglePhaseLiquid_lam[i])),
      alpha_SinglePhase_Liquid[i],
      mediums[i].x_th + 0.02,
      deltax=0.02);
    // Without flow the coefficient after dryout goes to 0: at least the laminar one of the vapor
    alpha_dry[i] = TRANSFORM.Math.spliceTanh(
      alpha_SinglePhase_Vapor[i],
      noEvent(max(alphas_PostCHF[i], alpha_SinglePhaseVapor_lam[i])),
      x_vapor[i] - (0.95 + 0.15*drops[i]),
      deltax=0.05 + 0.05*drops[i]);
    alphas_warm[i] = TRANSFORM.Math.spliceTanh(
      alpha_dry[i],
      alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i],
      mediums[i].x_th - x_dry[i],
      deltax=dx_CHF);
    // A wall colder than saturation is wet by condensation, whatever the quality of the vapor is
    alphas[i] = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_CondensingWall(
      alpha=alphas_warm[i],
      alpha_condensation=TRANSFORM.Math.spliceTanh(
        noEvent(max({alphas_Condensation[i], alpha_SinglePhaseLiquid_lam[i], 3.66*mediums[i].lambda_lsat/dimensions[i]})),
        alpha_SinglePhase_Liquid[i],
        mediums[i].x_th + 0.02,
        deltax=0.02),
      alpha_vapor=alpha_SinglePhase_Vapor[i],
      T_fluid=Ts_fluid[i],
      T_sat=mediums[i].sat.Tsat,
      T_wall=Ts_wall[i],
      p_reduced=mediums[i].p/Medium.fluidConstants[1].criticalPressure);
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer to a fluid that boils along a wall, with a laminar and a turbulent coefficient for liquid and for vapor and Chen's coefficient for boiling. The thermodynamic quality decides, with a smooth change from one to the next.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The change from liquid to boiling takes place at qualities of -0.04 to 0: liquid just below saturation gets a part of the boiling coefficient, half of it at -0.02, and from 0 on all of it.</li>
<li>The coefficients of boiling and of condensation are at least the laminar one of the liquid, for condensation at least that of saturated liquid, so heat still flows when the flow stops.</li>
<li>Boiling ends at the steam quality <code>x_CHF</code>, where the film on the wall dries out. The default is <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF.Konkov_quality\">Konkov_quality</a> for a heat flux <code>q_CHF</code> of 500 kW/m2, at most 0.9. It is made for water in tubes: for a rod bundle or another fluid set <code>x_CHF</code>, for example with <code>EPRI_quality</code>.</li>
<li>The heat flux of the segment does not act on <code>x_CHF</code>, and departure from nucleate boiling at low quality is not covered.</li>
<li>On a wall colder than saturation vapor condenses, whatever its quality is, and the wall does not dry out. There <code>alphas_Condensation</code> acts, by default <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_Shah_Condensation\">alpha_Shah_Condensation</a>, for pure vapor in tubes (water up to about 97 bar). The change takes place while the wall is 0 to 2 K colder than saturation. Superheated vapor gives its own part of the heat with the vapor coefficient.</li>
<li>After dryout <code>alphas_PostCHF</code> acts. In a pipe where steam becomes dry, it changes to the vapor coefficient from a quality of 1 to 1.2: the vapor next to a hot wall is hotter than at equilibrium, so it still carries droplets there. A pipe that contains only dry steam has the vapor coefficient. The default is <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme\">alpha_GroeneveldDelorme</a>, for vapor hotter than saturation with droplets in it. It is made for water; close behind the place of dryout the real coefficient is higher.</li>
</ul>
<h4>Use</h4>
<ul>
<li>At a wall colder than saturation your own boiling coefficient does not act: set <code>alphas_Condensation</code>.</li>
<li><code>x_CHF</code> is one value for all segments, by default the lowest of them. <code>dx_CHF</code> is the half width of the change there, above 0 and at most 0.5, and <code>x_CHF</code> acts as at most <code>1 - dx_CHF</code>, so that boiling has ended at a quality of 1.</li>
<li><code>x_low</code> decides whether droplets can be left. By default it is the lower quality of the first and the last segment; from 0.9 to 1 the pipe changes from wet to dry. Set it to 0 where the steam comes from boiling that these two do not show: behind another component, in a pipe wet only in the middle, or with one or very few segments. Otherwise the wall comes out too cold there.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/Alphas_TwoPhase_5Region.html\">Heat transfer models for a convection resistance</a> (web page).</p>
</html>"));
end Alphas_TwoPhase_5Region;
