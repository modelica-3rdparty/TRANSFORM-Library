within TRANSFORM.HeatExchangers.Sizing;
model Sizing_EffectivenessNTU "Effectiveness-NTU sizing model without fluid ports"
  replaceable record CalcType =
      TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType.Option1
    constrainedby TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType.PartialCalcType
    "Select variables to be calculated" annotation (choicesAllMatching=true);
  CalcType calcType "Given and calculated quantities"
    annotation (Placement(transformation(extent={{84,84},{96,96}})));
  replaceable model EffectivenessNTU =
      TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations.ConcentricTube
    constrainedby TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations.PartialEffectivenessNTU
    "Select effectiveness-NTU method" annotation (choicesAllMatching=true);
  EffectivenessNTU effectivenessNTU(
    C_1=C_1,
    C_2=C_2,
    C_min=C_min,
    C_max=C_max,
    C_r=C_min/C_max,
    inputNTU=inputNTU,
    u=if inputNTU then calcType.NTU else calcType.epsilon) "Effectiveness-NTU relation"
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));
  parameter Boolean inputNTU=true "= true if NTU is given (u = NTU), false if the effectiveness is"
    annotation (Dialog(tab="Advanced"));
  SI.ThermalConductance C_1 "Stream 1 heat capacity rate";
  SI.ThermalConductance C_2 "Stream 2 heat capacity rate";
  SI.HeatFlowRate Q_flow_max "Maximum heat transfer rate";
protected
  SI.ThermalConductance C_min=min(C_1, C_2);
  SI.ThermalConductance C_max=max(C_1, C_2);
equation
  if inputNTU then
    calcType.epsilon = effectivenessNTU.y;
  else
    calcType.NTU = effectivenessNTU.y;
  end if;
  C_1 = calcType.m_flow_1*calcType.cp_1;
  C_2 = calcType.m_flow_2*calcType.cp_2;
  calcType.Q_flow = calcType.m_flow_1*calcType.cp_1*(calcType.T_1_hot -
    calcType.T_1_cold);
  calcType.Q_flow = calcType.m_flow_2*calcType.cp_2*(calcType.T_2_hot -
    calcType.T_2_cold);
  Q_flow_max = C_min*max(calcType.T_1_hot - calcType.T_2_cold, calcType.T_2_hot -
    calcType.T_1_cold);
  calcType.epsilon = calcType.Q_flow/Q_flow_max;
  calcType.NTU = calcType.U*calcType.surfaceArea/C_min;
  annotation (
    defaultComponentName="sizing",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Effectiveness-NTU calculation of a heat exchanger [Incropera2007, Chapter 11], without fluid ports: it rates an exchanger of known area or finds the area for a known duty. Each fluid has one specific heat, so it fits single phase fluids.</p>
<h4>Use</h4>
<ul>
<li>Stream 1 is the hot one.</li>
<li><code>CalcType</code> decides which quantities are given. For another combination, copy <code>Option1</code> or <code>Option2</code> and make each given quantity a parameter.</li>
<li><code>EffectivenessNTU</code> sets the flow arrangement.</li>
</ul>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
</html>"));
end Sizing_EffectivenessNTU;
