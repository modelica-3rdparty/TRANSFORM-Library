within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector HeatPort
  "Interface for one-dimensional heat transfer"
  flow Modelica.Units.SI.HeatFlowRate Q_flow
    "Heat flow rate, positive into the component";
  Modelica.Units.SI.Temperature T "Temperature at the connection point";
end HeatPort;
