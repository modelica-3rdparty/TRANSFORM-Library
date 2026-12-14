within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_3Region
  "User specified alpha | Two phase | 3 regions: liquid, boiling, vapor"
  extends PartialTwoPhase;
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseLiquid={{
      mediaProps[i].lambda/dimensions[i]*
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow.Nu_DittusBoelter(
      Res[i],
      Prs[i]) for j in 1:nSurfaces} for i in 1:nHT}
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
  input SI.CoefficientOfHeatTransfer[nHT,nSurfaces] alpha_SinglePhaseVapor={{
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
  input Real HT_width[2]={0.02,0.02}
   "Half width of each transition, in units of Var_smooth"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real HT_smooth[2]={0,0.9}
    "Value of Var_smooth at each transition between regions"
    annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real Var_smooth[nHT]=mediaProps.alphaV
    "Variable that decides the region"
    annotation (Dialog(tab="Advanced",group="Inputs"));
protected
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated;
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j] =
        TRANSFORM.Math.spliceTanh(
        alpha_TwoPhaseSaturated[i, j],
        alpha_SinglePhaseLiquid[i, j],
        Var_smooth[i] - HT_smooth[1],
        deltax=HT_width[1]);
      alphas[i, j] =
        TRANSFORM.Math.spliceTanh(
        alpha_SinglePhaseVapor[i, j],
        alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j],
        Var_smooth[i] - HT_smooth[2],
        deltax=HT_width[2]);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat transfer for a fluid that boils along the pipe. The void fraction of the bulk fluid decides for each segment between a liquid, a boiling and a vapor coefficient, with a smooth change from one to the next.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>There is no critical heat flux: the boiling coefficient holds up to the change to vapor, however high the heat flux. <code>Alphas_TwoPhase_3Region_CHFtransition</code> has that limit.</li>
<li>The liquid and the vapor coefficient are turbulent at every Reynolds number and go to zero with the flow. Use <code>Alphas_TwoPhase_5Region</code> where the flow is laminar or can stop.</li>
<li>The boiling coefficient is based on Chen's correlation, which was made for vertical flow of nonmetallic fluids below the critical heat flux, at qualities of about 1 to 70 % [Chen1962, p. 3 and 16]. For other cases, set <code>alpha_TwoPhaseSaturated</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>HT_smooth[1]</code> is the middle of the change from liquid to boiling. Set it to <code>HT_width[1]</code> or more to give liquid its own coefficient; with the default 0, liquid gets the mean of the two.</li>
</ul>
<h4>References</h4>
<p>[Chen1962] Chen, J. C. <i>A Correlation for Boiling Heat Transfer to Saturated Fluids in Convective Flow</i>. Brookhaven National Laboratory, BNL-6672, 1962. https://doi.org/10.2172/4636495</p>
</html>"));
end Alphas_TwoPhase_3Region;
