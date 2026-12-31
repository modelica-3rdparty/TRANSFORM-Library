within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces;
model VariableArea
  "Balances Q_flow and T for a variable area (e.g., liquid/vapor) connected to a fixed area (e.g., wall)"
  parameter Integer nVar = 1 "# of variable nodal areas";
  parameter Integer nFixed = 1 "# of fixed nodal areas";
  input SI.Area[nVar] surfaceAreas_Var "Variable surface areas, same total as surfaceAreas_Fixed" annotation(Dialog(group="Inputs"));
  input SI.Area[nFixed] surfaceAreas_Fixed "Fixed surface areas, same total as surfaceAreas_Var" annotation(Dialog(group="Inputs"));
  Real[nVar,nFixed] fA "Weighted average area correction factors";
  Real[nVar,nFixed] f "Weighted area correction factors";
  TRANSFORM.HeatAndMassTransfer.Interfaces.HeatPorts_Flow heatPorts_Var[nVar] "Heat ports of the variable areas"
    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=-90,
        origin={-100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={-100,0})));
  TRANSFORM.HeatAndMassTransfer.Interfaces.HeatPorts_Flow heatPorts_Fixed[nFixed] "Heat ports of the fixed areas"
    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=-90,
        origin={100,0}), iconTransformation(
        extent={{-40,-10},{40,10}},
        rotation=-90,
        origin={100,0})));
algorithm
    (fA,f) :=Math.meanFactor(surfaceAreas_Var, surfaceAreas_Fixed);
    fA := DiscretizedModels.BaseClasses.Functions.emptyZoneShares(fA, surfaceAreas_Var, surfaceAreas_Fixed);
equation
  assert(abs(sum(surfaceAreas_Var)-sum(surfaceAreas_Fixed)) <= 1e-9*sum(surfaceAreas_Fixed), "Total variable and fixed surface areas must be equal");
  // fA has to be the overlap of the two divisions: otherwise heat gets lost or goes to the wrong fixed area
  for i in 1:nVar loop
    assert(abs(sum(fA[i,:]) - 1) <= 1e-6,
      "The shares fA of a variable area in the fixed areas do not add up to 1: heat would be lost");
  end for;
  for j in 1:nFixed loop
    assert(abs(fA[:,j]*surfaceAreas_Var - surfaceAreas_Fixed[j]) <= 1e-6*sum(surfaceAreas_Fixed),
      "The shares fA of the variable areas in a fixed area do not add up to its size: they are not the overlap of the two divisions");
  end for;
  for i in 1:nVar loop
    heatPorts_Var[i].T = fA[i,:]*heatPorts_Fixed[:].T;
  end for;
  // The same shares spread the heat of a variable area over its fixed areas
  for j in 1:nFixed loop
    heatPorts_Fixed[j].Q_flow = -fA[:,j]*heatPorts_Var[:].Q_flow;
  end for;
  annotation (defaultComponentName="variableArea",
  Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-100,100},{0,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{0,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{0,70},{100,70}}, color={0,0,0}),
        Line(points={{0,26},{100,26}}, color={0,0,0}),
        Line(points={{0,-42},{100,-42}},          color={0,0,0}),
        Line(
          points={{-100,0},{-80,0},{-68,10},{-50,-12},{-34,10},{-20,0},{0,0}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Ellipse(
          extent={{-54,54},{-46,46}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-54,-46},{-46,-54}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{46,90},{54,82}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{46,52},{54,44}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{46,-6},{54,-14}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{46,-66},{54,-74}},
          fillColor={199,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None)}),
    Documentation(info="<html>
<p>Lays zones whose size changes, such as the liquid and the vapor in a tank, along the fixed areas of a wall. The zones and the wall areas each lie in order, and both start at the same end.</p>
<h4>Equations</h4>
<p><code>fA[i, j]</code> is the part of zone <code>i</code> that lies on wall area <code>j</code>:</p>
<pre>
heatPorts_Var[i].T = sum(fA[i, j]*heatPorts_Fixed[j].T for j in 1:nFixed)
heatPorts_Fixed[j].Q_flow = -sum(fA[i, j]*heatPorts_Var[i].Q_flow for i in 1:nVar)
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>A zone sees the mean temperature of the wall it covers, and its heat is spread evenly over its area.</li>
<li>Zones and wall areas must have the same total area; otherwise the run stops with a message. A zone may be empty: it then has the temperature of the wall at its border, and heat given to it goes there.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Interfaces/VariableArea.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end VariableArea;
