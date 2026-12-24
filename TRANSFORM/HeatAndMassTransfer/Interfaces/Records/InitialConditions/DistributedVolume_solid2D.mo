within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions;
record DistributedVolume_solid2D "Material and start temperatures of a 2-D discretized solid"
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.Material_solid;
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.Ts2D(
      T_a1_start=Material.T_reference, T_a2_start=Material.T_reference);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Material and start temperatures of a solid divided in two directions. The port temperatures are <code>T_reference</code> of the material by default, and every volume starts at their mean.</p>
</html>"));
end DistributedVolume_solid2D;
