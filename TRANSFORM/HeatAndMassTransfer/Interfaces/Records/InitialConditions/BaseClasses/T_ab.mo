within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record T_ab "Start temperatures at two ports"
  parameter SI.Temperature T_a_start
      "Start temperature at port_a"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_b_start=T_a_start
      "Start temperature at port_b"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Adds the start temperatures at two ports. The second is equal to the first unless it is set.</p>
</html>"));
end T_ab;
