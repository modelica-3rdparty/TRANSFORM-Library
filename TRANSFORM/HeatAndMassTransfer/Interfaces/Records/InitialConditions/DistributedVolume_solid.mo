within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions;
record DistributedVolume_solid "Material and start temperatures of a solid with nodes in a row"
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.Material_solid;
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.Ts(
      T_a_start=Material.T_reference);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Material and start temperatures of a solid with <code>n</code> nodes in a row. The start temperature is <code>T_reference</code> of the material by default.</p>
</html>"));
end DistributedVolume_solid;
