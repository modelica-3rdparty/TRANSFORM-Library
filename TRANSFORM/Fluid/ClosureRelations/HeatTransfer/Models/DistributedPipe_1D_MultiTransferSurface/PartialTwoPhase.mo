within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
partial model PartialTwoPhase "Base heat transfer model for two phase flow"
  extends PartialHeatTransfer_setQ_flows(
      use_propertyTemperature=true,
      redeclare replaceable package Medium =
        Modelica.Media.Water.StandardWater
      constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium);
  TRANSFORM.Media.BaseProperties2Phase[nHT] mediaProps(redeclare package Medium =
        Medium, state=states) "Bulk fluid properties"
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
//   TRANSFORM.Media.BaseProperties2Phase[nHT,nSurfaces] mediums_film(redeclare
//       package
//       Medium =
//         Medium, state=states_film) "Film fluid properties"
//     annotation (Placement(transformation(extent={{-80,-100},{-60,-80}})));
  SI.ReynoldsNumber Res_liquid[nHT]={noEvent(if mediaProps[i].x_abs > 0 and mediaProps[i].x_abs < 1 then abs(m_flows[i])/crossAreas[i]*
      dimensions[i]/mediaProps[i].mu_lsat else Res[i]) for i in 1:nHT}
    "Reynolds number of the liquid: the whole flow as saturated liquid between liquid and vapor, else the bulk fluid";
  SI.PrandtlNumber Prs_liquid[nHT]={noEvent(if mediaProps[i].x_abs > 0 and mediaProps[i].x_abs < 1 then mediaProps[i].mu_lsat*
      mediaProps[i].cp_lsat/mediaProps[i].lambda_lsat else Prs[i]) for i in 1:nHT} "Prandtl number of the liquid";
  SI.ThermalConductivity lambdas_liquid[nHT]={noEvent(if mediaProps[i].x_abs > 0 and mediaProps[i].x_abs < 1 then mediaProps[i].lambda_lsat
       else mediaProps[i].lambda) for i in 1:nHT} "Thermal conductivity of the liquid";
  SI.ReynoldsNumber Res_vapor[nHT]={abs(m_flows[i])/crossAreas[i]*dimensions[i]*noEvent(if mediaProps[i].x_abs < 1 then (
      mediaProps[i].x_abs + (1 - mediaProps[i].x_abs)*mediaProps[i].rho_vsat/mediaProps[i].rho_lsat)/mediaProps[i].mu_vsat else 1/
      mediaProps[i].mu) for i in 1:nHT}
    "Reynolds number of the vapor: saturated vapor at the velocity of the mixture, or the bulk fluid if it is all vapor";
  SI.PrandtlNumber Prs_vapor[nHT]={noEvent(if mediaProps[i].x_abs < 1 then mediaProps[i].mu_vsat*mediaProps[i].cp_vsat/mediaProps[
      i].lambda_vsat else Prs[i]) for i in 1:nHT} "Prandtl number of the vapor";
  SI.ThermalConductivity lambdas_vapor[nHT]={noEvent(if mediaProps[i].x_abs < 1 then mediaProps[i].lambda_vsat else mediaProps[i].lambda)
      for i in 1:nHT} "Thermal conductivity of the vapor";
protected
  function alpha_film=TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme (redeclare package Medium = Medium)
    "Heat transfer coefficient after dryout, below a quality of 1";
equation
  m_flows =vs .* mediaProps.d .* crossAreas;
  Res =mediaProps.d .* dimensions .* abs(vs) ./ mediaProps.mu;
  Prs =Medium.prandtlNumber(states);
//   for i in 1:nHT loop
//     for j in 1:nSurfaces loop
//       vs_film[i, j] = vs[i]*mediums[i].d/mediums_film[i,j].d;
//       Res_film[i, j] = mediums_film[i,j].d* dimensions[i]* abs(vs_film[i,j])/ mediums_film[i,j].mu;
//       Prs_film[i, j] = Medium.prandtlNumber(states_film[i,j]);
//     end for;
//   end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialTwoPhase;
