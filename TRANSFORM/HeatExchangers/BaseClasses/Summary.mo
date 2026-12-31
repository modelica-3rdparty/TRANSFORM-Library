within TRANSFORM.HeatExchangers.BaseClasses;
record Summary "Summary of the thermal resistances and heat flows"
  extends Icons.Record;
  SI.ThermalResistance R_shell "Thermal resistance between shell and wall" annotation (Dialog(group="Inputs"));
  SI.ThermalResistance R_tubeWall "Thermal resistance through the wall" annotation (Dialog(group="Inputs"));
  SI.ThermalResistance R_tube "Thermal resistance between tube and wall" annotation (Dialog(group="Inputs"));
  SI.HeatFlowRate Q_flow_shell=0 "Heat flow from the tube wall into the shell side fluid" annotation (Dialog(group="Inputs"));
  SI.HeatFlowRate Q_flow_tube=0 "Heat flow from the tube wall into the tube side fluid" annotation (Dialog(group="Inputs"));
  SI.HeatFlowRate Q_flow_tubeWall=0 "Heat flow that the tube wall takes up from both fluids" annotation (Dialog(group="Inputs"));
  annotation (
    defaultComponentName="summary",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Thermal resistances of a heat exchanger collected for plots: shell side, wall and tube side. The largest one limits the heat transfer. The heat exchanger model fills it as <code>summary</code>; it adds nothing to the equations.</p>
<p>The shell and tube side values are those of convection alone: an added resistance <code>R_add</code> of the heat transfer models and radiation are left out. The sum of the three is the resistance from fluid to fluid only if the coefficients are the same along the exchanger. Where the heat transfer coefficient is zero, as some correlations give for a fluid at rest, the resistance is a very large number.</p>
<p>The heat flows are those of all tubes and all parallel heat exchangers. In a steady state, without heat generation in the wall, <code>Q_flow_shell</code> and <code>Q_flow_tube</code> are equal and opposite, and <code>Q_flow_tubeWall</code> is zero. Heat through the additional surfaces of either side is not included.</p>
</html>"));
end Summary;
