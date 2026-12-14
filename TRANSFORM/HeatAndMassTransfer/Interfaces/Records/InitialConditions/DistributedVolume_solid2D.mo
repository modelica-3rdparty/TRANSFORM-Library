within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions;
record DistributedVolume_solid2D "Material and start temperatures of a 2-D discretized solid"
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.Material_solid;
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.Ts2D(
      T_a1_start=Material.T_reference, T_a2_start=Material.T_reference);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end DistributedVolume_solid2D;
