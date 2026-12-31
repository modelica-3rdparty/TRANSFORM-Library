within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces;
model ScalePower "Scales the heat flow rate of one element to nParallel elements"
  parameter Real nParallel=1 "# of parallel heated elements";
  parameter Integer nNodes = 1 "# of nodes";
  parameter Boolean counterCurrent = false
    "= true to reverse the node order between the two sides";
  Modelica.Fluid.Interfaces.HeatPorts_a heatPorts_a[nNodes] "Heat ports of one element" annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={-100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={-100,0})));
  Modelica.Fluid.Interfaces.HeatPorts_b heatPorts_b[nNodes] "Heat ports of the nParallel elements together" annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={100,0})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow prescribedHeatFlow[nNodes] "Heat flow source at each node of heatPorts_b"
    annotation (Placement(transformation(extent={{-8,-10},{12,10}})));
equation
  if not counterCurrent then
    for i in 1:nNodes loop
    prescribedHeatFlow[i].Q_flow =nParallel*heatPorts_a[i].Q_flow;
    prescribedHeatFlow[i].port.T = heatPorts_a[i].T;
    end for;
  elseif counterCurrent then
    for i in 1:nNodes loop
    prescribedHeatFlow[nNodes-(i-1)].Q_flow =nParallel*heatPorts_a[i].Q_flow;
    prescribedHeatFlow[nNodes-(i-1)].port.T = heatPorts_a[i].T;
    end for;
  end if;
  connect(prescribedHeatFlow.port, heatPorts_b)
    annotation (Line(points={{12,0},{100,0}},         color={191,0,0}));
  annotation (Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={Rectangle(
          extent={{-86,38},{86,-38}},
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),            Text(
          extent={{-28,38},{28,-42}},
          textColor={0,0,0},
          textString="P -> nElem*P

T -> T")}),
    Documentation(info="<html>
<p>Joins the nodes of one modeled element, such as a fuel rod, to a component that all <code>nParallel</code> equal elements heat. Both sides have the same temperatures.</p>
<h4>Equations</h4>
<p>The nodes <code>j</code> are the same as <code>i</code>, or run in the reversed order, <code>j = nNodes + 1 - i</code>, with <code>counterCurrent = true</code>:</p>
<pre>
heatPorts_b[j].Q_flow = -nParallel*heatPorts_a[i].Q_flow
heatPorts_b[j].T = heatPorts_a[i].T
</pre>
<h4>Use</h4>
<ul>
<li>Connect the modeled element to <code>heatPorts_a</code>. For new models, <code>HeatAndMassTransfer.BoundaryConditions.Heat.ParallelFlow</code> scales a single port and <code>CounterFlow</code> reverses the order.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Interfaces/ScalePower.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end ScalePower;
