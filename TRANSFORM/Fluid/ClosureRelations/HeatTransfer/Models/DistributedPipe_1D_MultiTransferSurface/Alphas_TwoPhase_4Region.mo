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
      inside=min(mediaProps[i].x_abs - x_dry[i, j] + dx_CHF, 1.2 - 0.2*cooled[i, j] - x_vapor[i])) for j in 1:nSurfaces} for i in 1:nHT}
    "Coefficient of heat transfer after dryout, up to a quality of 1.2, on a cooled wall 1"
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
    "Highest wall temperature at which properties of the medium are used after dryout"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  SItf.NonDim x_dry[nHT,nSurfaces] "Quality at the end of boiling, with the effect of a cooled wall";
  SItf.NonDim cooled[nHT,nSurfaces] "1 for a wall colder than the fluid, else 0";
  SItf.NonDim x_vapor[nHT] "Thermodynamic quality; above the critical pressure all is vapor";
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
    x_vapor[i] = noEvent(if mediaProps[i].p < Medium.fluidConstants[1].criticalPressure then mediaProps[i].x_th else 2);
    for j in 1:nSurfaces loop
      // Vapor that condenses on a colder wall keeps it wet: no dryout
      x_dry[i, j] = noEvent(min(1 - dx_CHF, max(dx_CHF, TRANSFORM.Math.spliceTanh(
        max(0.9, x_CHF[i]),
        x_CHF[i],
        Ts_fluid[i] - Ts_wall[i, j] - 1,
        deltax=1))));
      // Next to a hotter wall the vapor is hotter than at equilibrium, and drops are left in it, beyond a quality of 1. Vapor that cools down has neither
      cooled[i, j] = TRANSFORM.Math.spliceTanh(
        1,
        0,
        Ts_fluid[i] - Ts_wall[i, j] - 1,
        deltax=1);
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
        x_vapor[i] - (1.1 - 0.15*cooled[i, j]),
        deltax=0.1 - 0.05*cooled[i, j]);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Alphas_TwoPhase_3Region</code>, with other names of the coefficients. What is said there about liquid below saturation, the start of boiling and the coefficient after dryout holds here too.</p>
<h4>Use</h4>
<ul>
<li>The change to the post-CHF coefficient is at the steam quality <code>x_CHF</code>, with the default and its limits given there. On a wall that is 2 K or more colder than the fluid it is at 0.9 or <code>x_CHF</code>, the larger: vapor that condenses keeps the wall wet. The change to vapor is at a quality of 1 to 1.2, on a wall colder than the fluid at 0.9 to 1.</li>
<li>Only the first elements of <code>HT_smooth</code> and <code>HT_width</code> have an effect. The others are kept so that models still translate, and go in 2.0.0.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/HeatTransfer/Models/DistributedPipe_1D_MultiTransferSurface/Alphas_TwoPhase_4Region.html\">Wall heat transfer of a boiling fluid in pipes</a> (web page).</p>
</html>"));
end Alphas_TwoPhase_4Region;
