within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record Ts1D "Start temperatures of a 1-D discretized solid"
  parameter Integer ns[1](each min=1)={1} "# of nodes in each dimension {1}";
  parameter SI.Temperature T_a1_start = 273.15 "Start temperature at port_a1, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_b1_start=T_a1_start "Start temperature at port_b1, averaged into Ts_start"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start[ns[1]]= fill((T_a1_start+T_b1_start)/2,ns[1])
         "Start temperature of each volume, from port_a1 to port_b1"
    annotation(Evaluate=true, Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Ts1D;
