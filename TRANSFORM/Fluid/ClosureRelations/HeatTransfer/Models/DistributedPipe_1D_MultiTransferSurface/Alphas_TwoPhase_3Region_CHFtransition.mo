within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Alphas_TwoPhase_3Region_CHFtransition
  "User specified alpha | Two phase | 3 regions: liquid, boiling, vapor past CHF"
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
  input Real HT_width[3]={0.02,0.02,0.02}
   "Half width of the change from liquid to boiling, in units of Var_smooth; only [1] has an effect"
   annotation (Dialog(tab="Advanced",group="Inputs"));
  input Real Var_smooth[nHT]=mediaProps.x_th
    "Variable that decides between liquid and boiling, which is complete at 0"
    annotation (Dialog(tab="Advanced",group="Inputs"));
//   input Real HT_smooth[nHT]={
//       HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF.EPRI_quality(
//       heatPorts[i, 1].Q_flow/surfaceAreas[i, 1],
//       sum(heatPorts[:, 1].Q_flow)/nHT,
//       mediaProps[i].x_th,
//       m_flows[i]/crossAreas[i],
//       mediaProps[i].p/mediaProps[i].p_crit) for i in 1:nHT}
//     "Smooth value for transition between regions with phase transition"
//     annotation (Dialog(tab="Advanced", group="Inputs"));
protected
  SI.CoefficientOfHeatTransfer[nHT,nSurfaces]
    alpha_SinglePhase_Liquid_To_TwoPhaseSaturated;
public
  SDF.NDTable q[nHT](
    each dataset="/q",
    each nin=3,
    each readFromFile=true,
    each filename=Modelica.Utilities.Files.loadResource("modelica://TRANSFORM/Resources/data/chf/2006LUT.sdf"),
    each interpMethod=SDF.Types.InterpolationMethod.Akima,
    each extrapMethod=SDF.Types.ExtrapolationMethod.Hold)
    "Critical heat flux from the look-up table [W/m2]"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.RealExpression G[nHT](y=abs(m_flows) ./ crossAreas)
    "Mass flux [kg/(m2.s)]"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Modelica.Blocks.Sources.RealExpression x[nHT](y=mediaProps.x_th)
    "Thermodynamic quality"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Modelica.Blocks.Sources.RealExpression P1[nHT](y=mediaProps.p)
    "Pressure [Pa]"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j] =
        TRANSFORM.Math.spliceTanh(
        alpha_TwoPhaseSaturated[i, j],
        alpha_SinglePhaseLiquid[i, j],
        Var_smooth[i] + HT_width[1],
        deltax=HT_width[1]);
      alphas[i, j] =
        TRANSFORM.Math.spliceTanh(
        alpha_SinglePhaseVapor[i, j],
        alpha_SinglePhase_Liquid_To_TwoPhaseSaturated[i, j],
        Q_flows[i, j]/max(surfaceAreas[i, j], Modelica.Constants.eps) - q[i].y,
        deltax=100);
    end for;
  end for;
  Nus = alphas .* L_char ./ lambda;
  connect(P1.y, q.u[3]) annotation (Line(points={{-39,30},{-30,30},{-30,1.33333},
          {-12,1.33333}}, color={0,0,127}));
  connect(x.y, q.u[2])
    annotation (Line(points={{-39,0},{-12,0}}, color={0,0,127}));
  connect(G.y, q.u[1]) annotation (Line(points={{-39,-30},{-30,-30},{-30,-1.33333},
          {-12,-1.33333}}, color={0,0,127}));
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Alphas_TwoPhase_3Region</code>, but each surface of a segment changes to the vapor coefficient when its own heat flux exceeds the critical heat flux of the 2006 look-up table, and the thermodynamic quality decides between liquid and boiling.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The table is for water in a vertical tube of 8 mm diameter [Groeneveld2007]. No correction for another diameter or channel shape is applied.</li>
<li>The change from liquid to boiling takes place at qualities of <code>-2*HT_width[1]</code> to 0, by default -0.04 to 0, as in <code>Alphas_TwoPhase_3Region</code>. The change ends where <code>Var_smooth</code> is 0.</li>
<li>The vapor coefficient past the critical heat flux is that of <code>Alphas_TwoPhase_3Region</code> after dryout, with the same limit.</li>
<li>For heated walls only: a wall that cools vapor gets the boiling coefficient.</li>
</ul>
<h4>References</h4>
<p>[Groeneveld2007] Groeneveld, D. C. et al. <i>The 2006 CHF look-up table</i>. Nuclear Engineering and Design 237, 1909-1922, 2007. https://doi.org/10.1016/j.nucengdes.2007.02.014</p>
</html>"));
end Alphas_TwoPhase_3Region_CHFtransition;
