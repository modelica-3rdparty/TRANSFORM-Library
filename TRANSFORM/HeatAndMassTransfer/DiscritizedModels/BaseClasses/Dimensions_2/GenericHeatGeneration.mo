within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2;
model GenericHeatGeneration "Heat generation rate set for each volume"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen=0 "Heat generation rate in every volume, all parallel components"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1],nVs[2]]=fill(
      Q_gen,
      nVs[1],
      nVs[2]) "Heat generation rate in each volume, all parallel components, if not uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      Q_flows[i, j] = Q_gens[i, j];
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end GenericHeatGeneration;
