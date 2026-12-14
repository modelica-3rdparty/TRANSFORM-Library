within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model GenericHeatGeneration "Heat generation rate set for each volume"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen = 0 "Heat generation rate in every volume, all parallel components" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1]] = fill(Q_gen,nVs[1]) "Heat generation rate in each volume, all parallel components, if not uniform" annotation(Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    Q_flows[i] = Q_gens[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end GenericHeatGeneration;
