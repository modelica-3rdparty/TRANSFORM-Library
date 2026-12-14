within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model TotalHeatGeneration "Total heat generation rate split equally among the volumes"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen=0 "Heat generation rate of all volumes and parallel components together"
    annotation (Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1],nVs[2],nVs[3]]=fill(
      Q_gen/(nVs[1]*nVs[2]*nVs[3]),
      nVs[1],
      nVs[2],
      nVs[3]) "Heat generation rate in each volume, all parallel components, if not equal"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nVs[3] loop
        Q_flows[i, j, k] = Q_gens[i, j, k];
      end for;
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end TotalHeatGeneration;
