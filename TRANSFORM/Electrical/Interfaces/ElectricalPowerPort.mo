within TRANSFORM.Electrical.Interfaces;
connector ElectricalPowerPort "Electrical power connector"
  flow SI.Power W "Active power, positive into the component";
  SI.Frequency f "Frequency";
end ElectricalPowerPort;
