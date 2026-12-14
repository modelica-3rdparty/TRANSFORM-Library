within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector MolePort "Interface for one-dimensional trace substance transfer"
  parameter Integer nC = 1 "# of substances";
  flow SI.MolarFlowRate n_flow[nC]
    "Molar flow rate of each substance, positive into the component";
  Modelica.Units.SI.Concentration C[nC]
    "Concentration of each substance at the connection point";
end MolePort;
