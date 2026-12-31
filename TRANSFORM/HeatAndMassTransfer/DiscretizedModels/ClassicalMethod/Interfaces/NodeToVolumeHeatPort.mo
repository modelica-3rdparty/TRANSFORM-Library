within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces;
model NodeToVolumeHeatPort "Connects nodes on a surface to the heat ports of pipe volumes"
  parameter Integer nNodes(min=3)
    "# of nodes on the surface";
  final parameter Integer nV=nNodes - 1 "# of pipe volumes";
  Modelica.Fluid.Interfaces.HeatPorts_a heatPorts_FD[nNodes]
    "Heat ports of the finite difference nodes" annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={-100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={-100,0})));
  Modelica.Fluid.Interfaces.HeatPorts_b heatPorts_DynP[nV]
    "Heat ports of the pipe volumes" annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={100,0})));
equation
  heatPorts_DynP[1].Q_flow + heatPorts_FD[1].Q_flow + 0.5*heatPorts_FD[2].Q_flow = 0;
  for i in 2:nV - 1 loop
    heatPorts_DynP[i].Q_flow + 0.5*(heatPorts_FD[i].Q_flow + heatPorts_FD[i+1].Q_flow) = 0;
  end for;
  heatPorts_DynP[nV].Q_flow + 0.5*heatPorts_FD[nV].Q_flow + heatPorts_FD[nV+1].Q_flow = 0;
  for i in 1:nV loop
    heatPorts_DynP[i].T = 0.5*(heatPorts_FD[i].T + heatPorts_FD[i+1].T);
  end for;
  0.5*heatPorts_DynP[1].Q_flow + heatPorts_FD[1].Q_flow = 0;
  annotation (Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-86,36},{86,-34}},
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{17,-27},{23,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Line(
          points={{20,30},{80,30},{80,-30},{20,-30},{20,30}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Ellipse(
          extent={{77,-27},{83,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{77,33},{83,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{17,33},{23,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-83,33},{-77,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Line(
          points={{-80,0},{-80,30},{-20,30},{-20,0}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Line(
          points={{-80,0},{-20,0},{-20,-30},{-80,-30},{-80,0}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Ellipse(
          extent={{-23,-27},{-17,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-83,-27},{-77,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-23,33},{-17,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Text(
          extent={{-18,18},{18,-18}},
          textColor={0,0,0},
          textString="TO")}),
    Documentation(info="<html>
<p>Joins the surface nodes of a <code>NodeCentered</code> cylinder to the volumes of a pipe, which lie between neighboring nodes. The sum of the heat flow rates is the same on both sides.</p>
<h4>Equations</h4>
<p>Volume <code>i</code> lies between the nodes <code>i</code> and <code>i + 1</code>:</p>
<pre>
heatPorts_DynP[i].T = (heatPorts_FD[i].T + heatPorts_FD[i + 1].T)/2
heatPorts_DynP[i].Q_flow = -(heatPorts_FD[i].Q_flow + heatPorts_FD[i + 1].Q_flow)/2
</pre>
<p>The first and the last node belong to one volume only and give it all of their heat.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A node inside gives half of its heat flow rate to each of its two volumes, which is right for evenly spaced nodes.</li>
<li>There is one node more than volumes. The missing equation is that the first node gives half of the heat of the first volume. This holds where the heat flux is the same at the first two nodes, and is an approximation elsewhere. Nothing similar is set at the last node, so a profile and its mirror image do not give mirrored results.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Interfaces/NodeToVolumeHeatPort.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end NodeToVolumeHeatPort;
