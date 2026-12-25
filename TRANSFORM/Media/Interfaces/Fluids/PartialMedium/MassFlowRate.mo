within TRANSFORM.Media.Interfaces.Fluids.PartialMedium;
type MassFlowRate = SI.MassFlowRate (
    quantity="MassFlowRate." + mediumName,
    min=-1.0e5,
    max=1.e5) "Type for mass flow rate with medium specific attributes"
  annotation (Documentation(info="<html>
<p>Mass flow rate of the fluid ports of a medium, in kg/s. Its <code>quantity</code> holds the name of the medium, so that a tool can tell when ports of two different media are connected.</p>
</html>"));
