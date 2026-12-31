within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
record Summary "Convenience quantities of a discretized solid"
  extends Icons.Record;
  SI.Temperature T_effective "Unit cell mass averaged temperature"
    annotation (Dialog(group="Inputs"));
  SI.Temperature T_max "Maximum temperature" annotation (Dialog(group="Inputs"));
  SI.ThermalConductivity lambda_effective "Unit cell mass averaged thermal conductivity" annotation (Dialog(group="Inputs"));
  parameter Integer nVs[3]=zeros(3) "Number of volumes in each direction for the temperature profiles, 0: no profiles" annotation (Dialog(group="Inputs"));
  SI.Temperature Ts_1[nVs[1]]=zeros(nVs[1]) "Temperature along direction 1, averaged by mass over the others" annotation (Dialog(group="Inputs"));
  SI.Temperature Ts_2[nVs[2]]=zeros(nVs[2]) "Temperature along direction 2, averaged by mass over the others" annotation (Dialog(group="Inputs"));
  SI.Temperature Ts_3[nVs[3]]=zeros(nVs[3]) "Temperature along direction 3, averaged by mass over the others" annotation (Dialog(group="Inputs"));
  annotation (
    defaultComponentName="summary",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Quantities of a solid divided in three directions, collected for plots: temperature and conductivity averaged by mass over all volumes, the highest volume temperature, and the temperature along each direction, averaged by mass over the others. The conduction model fills it as <code>summary</code>; it adds nothing to the equations.</p>
</html>"));
end Summary;
