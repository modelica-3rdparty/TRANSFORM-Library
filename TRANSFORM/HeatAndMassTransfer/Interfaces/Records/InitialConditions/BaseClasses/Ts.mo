within TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses;
record Ts "Start temperatures of nodes between two ports"
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.nodes;
  extends TRANSFORM.HeatAndMassTransfer.Interfaces.Records.InitialConditions.BaseClasses.T_ab;
  parameter SI.Temperature[n] Ts_start=
      if n > 1 then
         linspace(T_a_start,T_b_start,n)
      else
        {(T_a_start+T_b_start)/2} "Start temperature of each node, from port_a to port_b"
    annotation(Evaluate=true, Dialog(tab = "Initialization",group="Start Value: Temperature"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Adds the start temperatures of <code>n</code> nodes in a row. By default they change linearly from <code>T_a_start</code> in the first node to <code>T_b_start</code> in the last; a single node takes the mean.</p>
</html>"));
end Ts;
