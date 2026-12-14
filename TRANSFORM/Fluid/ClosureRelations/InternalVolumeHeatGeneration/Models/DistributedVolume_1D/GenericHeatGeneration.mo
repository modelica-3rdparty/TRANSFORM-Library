within TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
model GenericHeatGeneration "User specified | Heat generation in each volume"
  extends PartialInternalHeatGeneration;
  input SI.HeatFlowRate Q_gen = 0 "Heat generated in each volume, all parallel pipes together" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gens[nV]=fill(Q_gen, nV)
    "Heat generated in each volume, if non-uniform"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nV loop
    Q_flows[i] = Q_gens[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end GenericHeatGeneration;
