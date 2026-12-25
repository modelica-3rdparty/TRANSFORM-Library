within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record T "Start temperature of a lumped volume"
  parameter SI.Temperature T_start "Start temperature"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Adds the parameter <code>T_start</code>, the start temperature of a single volume.</p>
</html>"));
end T;
