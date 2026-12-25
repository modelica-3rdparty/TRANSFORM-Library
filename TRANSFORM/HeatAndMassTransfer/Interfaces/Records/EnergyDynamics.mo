within TRANSFORM.HeatAndMassTransfer.Interfaces.Records;
record EnergyDynamics "Choice of the energy balance formulation"
  parameter Modelica.Fluid.Types.Dynamics energyDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Assumptions", group="Dynamics"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Adds the parameter <code>energyDynamics</code>, the choice of dynamic or steady energy balance and of its start condition.</p>
</html>"));
end EnergyDynamics;
