within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model TotalHeatGeneration "Total heat generation rate split equally among the volumes"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen = 0 "Heat generation rate of all volumes and parallel components together" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nVs[1]] = fill(Q_gen/nVs[1],nVs[1]) "Heat generation rate in each volume, all parallel components, if not equal" annotation(Dialog(group="Inputs"));
equation
  for i in 1:nVs[1] loop
    Q_flows[i] = Q_gens[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Every volume gets the same heat generation rate, whatever its size. Where the volumes differ in size, as in a cylinder divided along its radius, the generation per unit volume is therefore not uniform; use <code>VolumetricHeatGeneration</code> for that.</p>
</html>"));
end TotalHeatGeneration;
