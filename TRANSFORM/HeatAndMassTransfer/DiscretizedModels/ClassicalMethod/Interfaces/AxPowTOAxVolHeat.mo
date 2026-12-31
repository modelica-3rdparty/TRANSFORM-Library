within TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces;
model AxPowTOAxVolHeat
  "Converts axial section powers to volumetric heat at volume centers"
  import Modelica.Constants.pi;
  parameter Real nParallel=1 "# of parallel elements for power scaling";
  parameter Integer nR(min=2) "# of nodes in radial direction"
  annotation(Dialog(group="Nodalization"));
  parameter Integer nZ(min=2) "# of nodes in axial direction"
  annotation(Dialog(group="Nodalization"));
  input SI.Length r_inner "Inner radius, 0 for a solid cylinder"
  annotation(Dialog(group="Inputs"));
  input SI.Length r_outer "Outer radius of cylinder"
  annotation(Dialog(group="Inputs"));
  input SI.Length length "Length of cylinder"
  annotation(Dialog(group="Inputs"));
  Modelica.Blocks.Interfaces.RealInput Power_in[nZ]
    "Power of each axial section, sum of the nParallel elements"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput q_ppp[nR,nZ](each unit="W/m3")
    "Volumetric heat generation rate at each node of one element"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  SI.Volume volTotal = pi*(r_outer^2-r_inner^2)*length "Volume of one element";
  SI.Volume volAxial=volTotal/(nZ) "Volume of one axial section of an element";
  Real q_ppp_vol[nZ](each unit="W/m3") "Volumetric heat generation rate of each axial section";
equation
q_ppp_vol =Power_in/(nParallel*volAxial);
  for i in 1:nR loop
    for j in 1:nZ loop
    q_ppp[i,j] = q_ppp_vol[j];
  end for;
end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}),
                         graphics={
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
        Text(
          extent={{-98,30},{-42,-24}},
          textColor={0,0,0},
          textString="Power"),
        Text(
          extent={{-18,18},{18,-18}},
          textColor={0,0,0},
          textString="TO"),
        Text(
          extent={{48,16},{92,-12}},
          textColor={0,0,0},
          textString="q_ppp"),
        Line(
          points={{40,30},{100,30},{100,-30},{40,-30},{40,30}},
          color={0,0,0},
          pattern=LinePattern.Dot,
          thickness=0.5)}), Diagram(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>For the <code>AxVolCentered</code> methods; <code>AxialPowToNodeVolHeat_2DCyl</code> is the one for the <code>NodeCentered</code> methods. The axial sections have equal heights, and the power of a section is spread evenly over its cross section.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/DiscretizedModels/ClassicalMethod/Interfaces/AxPowTOAxVolHeat.html\">Finite difference cylinder</a> (web page).</p>
</html>"));
end AxPowTOAxVolHeat;
