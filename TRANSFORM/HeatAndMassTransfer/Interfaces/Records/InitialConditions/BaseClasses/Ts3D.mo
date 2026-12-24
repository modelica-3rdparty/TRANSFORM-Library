within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record Ts3D "Start temperatures of a 3-D discretized solid"
  parameter Integer ns[3](each min=1)={1,1,1} "# of nodes in each dimension {1,2,3}";
  parameter SI.Temperature T_a1_start = 273.15 "Start temperature at port_a1, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_b1_start=T_a1_start "Start temperature at port_b1, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_a2_start = 273.15 "Start temperature at port_a2, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_b2_start=T_a2_start "Start temperature at port_b2, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_a3_start = 273.15 "Start temperature at port_a3, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_b3_start=T_a3_start "Start temperature at port_b3, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start[ns[1],ns[2],ns[3]]= fill((T_a1_start+T_b1_start+T_a2_start+T_b2_start+T_a3_start+T_b3_start)/6,ns[1],ns[2],ns[3]) "Start temperature of each volume"
    annotation(Evaluate=true, Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Adds the start temperatures of a solid divided in three directions. By default every volume starts at the mean of the six port temperatures. For a profile, set <code>Ts_start</code>.</p>
</html>"));
end Ts3D;
