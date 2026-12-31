within TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
model Collector_2D "Joins a matrix of heat ports to one"
  parameter Integer n1(min=1)=1 "# of rows of collected heat flows";
  parameter Integer n2(min=1)=1 "# of columns of collected heat flows";
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  Interfaces.HeatPort_Flow port_a[n1,n2] "Heat ports that are joined" annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Interfaces.HeatPort_Flow port_b "Heat port with the sum of the heat flows" annotation (Placement(transformation(extent={{90,-10},{110,10}})));
equation
  port_b.Q_flow + sum(port_a.Q_flow) = 0;
  port_a.T = fill(port_b.T, n1, n2);
  annotation (defaultComponentName="collector",
  Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{
            100,100}}), graphics={
        Rectangle(
          extent={{-100,60},{100,-60}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-50,5},{50,-5}},
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid,
          origin={-85,0},
          rotation=90,
          pattern=LinePattern.None),
        Line(
          points={{-80,-50},{20,0},{90,0}},
          color={181,0,0}),
        Line(
          points={{20,0},{-80,-20}},
          color={181,0,0}),
        Line(
          points={{-80,50},{20,0}},
          color={181,0,0}),
        Line(
          points={{-80,20},{20,0}},
          color={181,0,0}),
        Text(
          extent={{-138,102},{142,62}},
          textString="%name",
          textColor={0,0,255},
          visible=showName)}),
    Documentation(info="<html>
<p>Joins <code>n1</code> times <code>n2</code> heat ports to one: <code>port_b</code> carries the sum of the heat flow rates, and all ports have one temperature. It is for components with a matrix of ports, such as a pipe with several heat transfer surfaces, <code>heatPorts[nV,nSurfaces]</code>. For a row of ports use <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Collector\">Collector</a>, and for more dimensions an array of these.</p>
<h4>Equations</h4>
<pre>
port_b.Q_flow + sum(port_a.Q_flow) = 0
port_a[i,j].T = port_b.T
</pre>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/BoundaryConditions/Heat/Collector_2D.html\">Heat boundaries, joints and sensors</a> (web page).</p>
</html>"));
end Collector_2D;
