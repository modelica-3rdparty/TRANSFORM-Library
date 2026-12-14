within TRANSFORM.Fluid.BoundaryConditions.BaseClasses;
partial model PartialFlowSource
    "Base model of a boundary that sets the mass flow rate"
  import Modelica.Constants;
    extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  parameter Integer nPorts=0 "# of ports" annotation(Dialog(connectorSizing=true));
  replaceable package Medium =
      Modelica.Media.Interfaces.PartialMedium
      "Medium model within the source"
     annotation (choicesAllMatching=true);
  Medium.BaseProperties medium "Fluid that leaves the boundary";
  Modelica.Fluid.Interfaces.FluidPort_b ports[nPorts](redeclare each package Medium =
               Medium, m_flow(each max=if flowDirection == Modelica.Fluid.Types.PortFlowDirection.Leaving
           then 0 else +Constants.inf, each min=if flowDirection == Modelica.Fluid.Types.PortFlowDirection.Entering
           then 0 else -Constants.inf)) "Fluid ports"
    annotation (Placement(transformation(extent={{90,10},{110,-10}})));
protected
  parameter Modelica.Fluid.Types.PortFlowDirection flowDirection=Modelica.Fluid.Types.PortFlowDirection.Bidirectional
    "Allowed flow direction" annotation (Evaluate=true, Dialog(tab="Advanced"));
equation
  assert(abs(sum(abs(ports.m_flow)) - max(abs(ports.m_flow))) <= Modelica.Constants.small, "FlowSource only supports one connection with flow");
  // Only one connection allowed to a port to avoid unwanted ideal mixing
  for i in 1:nPorts loop
    assert(cardinality(ports[i]) <= 1,"
each ports[i] of boundary shall at most be connected to one component.
If two or more connections are present, ideal mixing takes
place with these connections, which is usually not the intention
of the modeller. Increase nPorts to add an additional port.
");  ports[i].p          = medium.p;
     ports[i].h_outflow  = medium.h;
     ports[i].Xi_outflow = medium.Xi;
  end for;
  annotation (defaultComponentName="boundary", Documentation(info="<html>
<p>Base of the mass flow sources. As in <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.BaseClasses.PartialSource\">PartialSource</a> all ports give off the fluid of one state, <code>medium</code>, but its pressure comes from the connected component. The extending class sets the sum of the port flows; only one port may carry flow.</p>
</html>"),
    Icon(graphics={
        Text(
          extent={{-149,134},{151,94}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}));
end PartialFlowSource;
