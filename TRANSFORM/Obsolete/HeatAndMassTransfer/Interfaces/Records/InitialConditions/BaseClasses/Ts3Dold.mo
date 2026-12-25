within TRANSFORM.Obsolete.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record Ts3Dold
  parameter Integer ns[3](each min=1)={1,1,1} "# of nodes in each dimension {1,2,3}";
  parameter SI.Temperature T_ref = 273.15 "Reference temperature for uniform initialization" annotation(Evaluate=true, Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start[ns[1],ns[2],ns[3]]= fill(T_ref,ns[1],ns[2],ns[3]) "Start temperature of each volume"
    annotation(Evaluate=true, Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (obsolete="Obsolete record - removed in 1.5.0; use TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.Ts3D",
  Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Obsolete: an earlier form of <code>Ts3D</code> with one start temperature. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.Ts3D</code>.</p>
</html>"));
end Ts3Dold;
