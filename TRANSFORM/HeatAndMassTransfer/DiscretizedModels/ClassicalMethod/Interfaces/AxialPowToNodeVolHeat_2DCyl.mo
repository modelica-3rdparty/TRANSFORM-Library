within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces;
model AxialPowToNodeVolHeat_2DCyl
  "Converts axial section powers to volumetric heat at nodes"
  import Modelica.Constants.pi;
  parameter Real nParallel=1 "# of parallel elements for power scaling";
  parameter Integer nR(min=3) "# of nodes in radial direction";
  parameter Integer nZ(min=3) "# of nodes in axial direction";
  input SI.Length r_inner "Inner radius, 0 for a solid cylinder"
  annotation(Dialog(group="Inputs"));
  input SI.Length r_outer "Outer radius of cylinder"
  annotation(Dialog(group="Inputs"));
  input SI.Length length "Length of cylinder"
  annotation(Dialog(group="Inputs"));
  Modelica.Blocks.Interfaces.RealInput Power_in[nZ - 1]
    "Power of each axial section, sum of the nParallel elements"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput q_ppp[nR,nZ](each unit="W/m3")
    "Volumetric heat generation rate at each node of one element"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  SI.Volume volTotal = pi*(r_outer^2-r_inner^2)*length "Volume of one element";
  SI.Volume volAxial=volTotal/(nZ - 1) "Volume of one axial section of an element";
  Real q_ppp_vol[nZ - 1](each unit="W/m3") "Volumetric heat generation rate of each axial section";
equation
q_ppp_vol =Power_in/(nParallel*volAxial);
  for i in 1:nR loop
  q_ppp[i,1] = q_ppp_vol[1];
    for j in 2:nZ - 1 loop
    q_ppp[i,j] = (q_ppp_vol[j-1] + q_ppp_vol[j])/2;
  end for;
    q_ppp[i, nZ] = q_ppp_vol[nZ - 1];
end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={
        Rectangle(
          extent={{-100,34},{100,-34}},
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-43,-27},{-37,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-103,-27},{-97,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-43,33},{-37,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-103,33},{-97,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{37,-27},{43,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{97,-27},{103,-33}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{37,33},{43,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{97,33},{103,27}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Line(
          points={{-100,30},{-40,30},{-40,-30},{-100,-30},{-100,30}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Line(
          points={{40,0},{100,0},{100,-30},{40,-30},{40,0}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Line(
          points={{40,0},{40,30},{100,30},{100,0}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5),
        Text(
          extent={{-98,30},{-42,-24}},
          textColor={0,0,0},
          textString="Power"),
        Text(
          extent={{-18,18},{18,-18}},
          textColor={0,0,0},
          textString="TO"),
        Text(
          extent={{50,28},{94,0}},
          textColor={0,0,0},
          textString="q_ppp"),
        Text(
          extent={{50,2},{94,-26}},
          textColor={0,0,0},
          textString="q_ppp")}),
    Documentation(info="<html>
<p>Volumetric heat generation rate at the nodes of a cylinder from the power of its axial sections. It is for the <code>NodeCentered</code> methods, with one section between each pair of neighboring axial nodes.</p>
<h4>Equations</h4>
<p>For the section <code>j</code> of height <code>length/(nZ - 1)</code> and the nodes <code>j</code> below and <code>j + 1</code> above it, at each radius <code>i</code>:</p>
<pre>
q_ppp_vol[j] = Power_in[j]/(nParallel*V[j])
q_ppp[i, j] = (q_ppp_vol[j - 1] + q_ppp_vol[j])/2
</pre>
<p>The first and the last node get the value of their only section. The heat of all nodes is then the power of all sections.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The nodes have to be evenly spaced, and the power of a section is spread evenly over its cross section.</li>
<li>A node between two sections gets the mean of the two, so a step in the power profile is smoothed.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Interfaces/AxialPowToNodeVolHeat_2DCyl.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end AxialPowToNodeVolHeat_2DCyl;
