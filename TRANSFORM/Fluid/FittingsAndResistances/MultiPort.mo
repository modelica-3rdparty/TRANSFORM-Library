within TRANSFORM.Fluid.FittingsAndResistances;
model MultiPort
  "Split one port into several, without a volume"
  function positiveMax
    extends Modelica.Icons.Function;
    input Real x;
    output Real y;
  algorithm
    y :=max(x, 1e-10);
  end positiveMax;
  import Modelica.Constants;
  replaceable package Medium=Modelica.Media.Interfaces.PartialMedium annotation(choicesAllMatching);
  // Ports
  parameter Integer nPorts_b=0
    "# of connections at ports_b"
    annotation(Dialog(connectorSizing=true));
  Modelica.Fluid.Interfaces.FluidPort_a port_a(
    redeclare package Medium=Medium) "Fluid port to the component that exposes a state"
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  Modelica.Fluid.Interfaces.FluidPorts_b ports_b[nPorts_b](
    redeclare each package Medium=Medium) "Fluid ports to the connected components"
    annotation (Placement(transformation(extent={{30,40},{50,-40}})));
  Medium.MassFraction ports_b_Xi_inStream[nPorts_b,Medium.nXi]
    "Mass fractions arriving at ports_b";
  Medium.ExtraProperty ports_b_C_inStream[nPorts_b,Medium.nC]
    "Trace substances arriving at ports_b";

  parameter Boolean showName=false "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
equation
  // Only one connection allowed to a port to avoid unwanted ideal mixing
  for i in 1:nPorts_b loop
    assert(cardinality(ports_b[i]) <= 1,"
each ports_b[i] of boundary shall at most be connected to one component.
If two or more connections are present, ideal mixing takes
place with these connections, which is usually not the intention
of the modeller. Increase nPorts_b to add an additional port.
");
  end for;
  // One relation that changes only where flows begin to oppose each other, so that it adds no event to a run without them
  assert(min(max(ports_b.m_flow), -min(ports_b.m_flow)) < 1e-4, "MultiPort: fluid enters through some of ports_b and leaves through others. The leaving fluid has the state of the volume at port_a, so the energy, species and trace substances of the entering flow are lost or made up. Use a volume with several ports, such as TRANSFORM.Fluid.Volumes.MixingVolume, in its place.",
    AssertionLevel.warning);
  // mass and momentum balance
  0 = port_a.m_flow + sum(ports_b.m_flow);
  ports_b.p = fill(port_a.p, nPorts_b);
  // mixing at port_a
  port_a.h_outflow = sum({positiveMax(ports_b[j].m_flow)*inStream(ports_b[j].h_outflow) for j in 1:nPorts_b})
                       / sum({positiveMax(ports_b[j].m_flow) for j in 1:nPorts_b});
  for j in 1:nPorts_b loop
     // expose stream values from port_a to ports_b
     ports_b[j].h_outflow  = inStream(port_a.h_outflow);
     ports_b[j].Xi_outflow = inStream(port_a.Xi_outflow);
     ports_b[j].C_outflow  = inStream(port_a.C_outflow);
     ports_b_Xi_inStream[j,:] = inStream(ports_b[j].Xi_outflow);
     ports_b_C_inStream[j,:] = inStream(ports_b[j].C_outflow);
  end for;
  for i in 1:Medium.nXi loop
    port_a.Xi_outflow[i] = (positiveMax(ports_b.m_flow)*ports_b_Xi_inStream[:,i])
                         / sum(positiveMax(ports_b.m_flow));
  end for;
  for i in 1:Medium.nC loop
    port_a.C_outflow[i] = (positiveMax(ports_b.m_flow)*ports_b_C_inStream[:,i])
                         / sum(positiveMax(ports_b.m_flow));
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=true,  extent={{-60,-60},
            {60,60}}),        graphics={
        Rectangle(
          extent={{-30,40},{30,-40}},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Line(
          points={{-40,0},{40,0}},
          color={0,128,255},
          thickness=1),
        Line(
          points={{-40,0},{40,26}},
          color={0,128,255},
          thickness=1),
        Line(
          points={{-40,0},{40,-26}},
          color={0,128,255},
          thickness=1),
        Text(
          extent={{-120,80},{120,40}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
                          Documentation(info="<html>
<p>Joins several components to one port that exposes a state, such as that of a pipe with <code>exposeState_b = true</code>, at one common pressure. While all of them feed the volume, their flows mix inside it. If they were connected directly to the volume's port, they would mix outside the volume, in the connection, which is normally not intended.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>All <code>ports_b</code> must flow in the same direction. While fluid enters through some of them and leaves through others, energy, species and trace substances are not conserved: <code>port_a</code> carries only the net flow, and the leaving fluid has the state of the volume. A warning says so when more than 1e-4 kg/s flow against each other. For such flows use a volume with several ports, such as <a href=\"modelica://TRANSFORM.Fluid.Volumes.MixingVolume\">MixingVolume</a>.</li>
</ul>
</html>"),
    Diagram(coordinateSystem(extent={{-60,-60},{60,60}})));
end MultiPort;
