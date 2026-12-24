within TRANSFORM.HeatExchangers.Sizing.Records.EffectivenessNTU_CalcType;
record Option1 "Calculate: T_1_cold, T_2_hot, Q_flow, epsilon, NTU"
  extends PartialCalcType;
  parameter SI.Temperature T_1_hot=523.15 "Stream 1 inlet temperature" annotation(Dialog(group="Stream 1"));
  SI.Temperature T_1_cold "Stream 1 outlet temperature" annotation(Dialog(group="Stream 1",enable=false));
  parameter SI.MassFlowRate m_flow_1=1.5 "Stream 1 mass flow rate" annotation(Dialog(group="Stream 1"));
  parameter SI.SpecificHeatCapacity cp_1=1000 "Stream 1 specific heat capacity" annotation(Dialog(group="Stream 1"));
  SI.Temperature T_2_hot "Stream 2 outlet temperature" annotation(Dialog(group="Stream 2",enable=false));
  parameter SI.Temperature T_2_cold=308.15 "Stream 2 inlet temperature" annotation(Dialog(group="Stream 2"));
  parameter SI.MassFlowRate m_flow_2=1 "Stream 2 mass flow rate" annotation(Dialog(group="Stream 2"));
  parameter SI.SpecificHeatCapacity cp_2=4197 "Stream 2 specific heat capacity" annotation(Dialog(group="Stream 2"));
  SI.HeatFlowRate Q_flow "Actual heat transfer rate" annotation(Dialog(group="Overall",enable=false));
  parameter SI.CoefficientOfHeatTransfer U=100
    "Overall heat transfer coefficient (NTU = U*A/C_min)" annotation(Dialog(group="Overall"));
  parameter SI.Area surfaceArea=40 "Heat transfer surface area" annotation(Dialog(group="Overall"));
  SItf.NonDim epsilon "Effectiveness" annotation(Dialog(group="Overall",enable=false));
  SItf.NonDim NTU "Number of transfer units" annotation(Dialog(group="Overall",enable=false));
  annotation (defaultComponentName="calcType",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Choice for <a href=\"modelica://TRANSFORM.HeatExchangers.Sizing.Sizing_EffectivenessNTU\">Sizing_EffectivenessNTU</a> when the heat exchanger is known: given are both inlet temperatures, both mass flow rates, the heat transfer coefficient and the area; calculated are both outlet temperatures, the heat flow rate, the effectiveness and NTU. This is for stream 1 as the hotter one; with <code>hotStream1 = false</code> the given temperatures are the outlets and the calculated ones the inlets.</p>
</html>"));
end Option1;
