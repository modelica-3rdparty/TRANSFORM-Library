within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
model Traditional_topcap "Cylinder | Flat bottom | Hemispherical top"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes.PartialDrumType;
  parameter SI.Length r_1 "Region 1 radius" annotation(Dialog(group="Region 1: Cylinder"));
  parameter SI.Height h_1 "Region 1 height" annotation(Dialog(group="Region 1: Cylinder"));
  parameter SI.Length r_2 "Region 2 radius" annotation(Dialog(group="Region 2: Top Spherical Cap"));
  SI.Area A_1c = pi*r_1^2 "Region 1 cross section";
  SI.Volume V_1 = A_1c*h_1 "Region 1 volume";
  SI.Volume V_2 = 0.5*4/3*pi*r_2^3 "Region 2 volume";
  SI.Area A_1w = 2*pi*r_1*h_1 "Region 1 total wall surface area";
  SI.Area A_2w = 0.5*4*pi*r_2^2 "Region 2 total wall surface area";
  SI.Height  height_total = h_1 + r_2 "Total vessel height";
algorithm
  V_total :=V_1 + V_2;
  // Level in a cap: the root of the cubic V = pi*(r^2*z - z^3/3), written for the whole cap. The limit of 1
  // is for rounding in an empty or full cap.
  assert(noEvent(V_liquid <= (1 + 1e-6)*V_total), "The liquid volume is larger than the vessel");
  surfaceArea_Wall_total :=A_1w + A_2w;
  crossArea_liquid :=1;
  crossArea_vapor :=1;
  level :=smooth(1, noEvent(if V_liquid <= V_1 then V_liquid/A_1c else h_1 +
    2*r_2*sin(asin(min(1, (V_liquid - V_1)/V_2))/3)));
  level_vapor := height_total - level;
  surfaceArea_VL :=smooth(1, noEvent(if V_liquid < V_1 then A_1c else pi*(r_2^2 - (
    level - h_1)^2)));
  surfaceArea_WL :=smooth(1, noEvent(if V_liquid < V_1 then 2*pi*r_1*level else
    A_1w + A_2w - 2*pi*r_2*(r_2 - (level - h_1))));
  Region :=noEvent(if level < h_1 then 1 else 2);
  surfaceArea_WV :=surfaceArea_Wall_total - surfaceArea_WL;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={
        Line(points={{-52,-18}}, color={0,0,0}),
        Ellipse(
          extent={{50,100},{-50,0}},
          fillColor={222,173,48},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-50,50},{50,-100}},
          pattern=LinePattern.None,
          fillColor={193,105,3},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Line(
          points={{0,-100},{0,100}},
          color={0,0,0},
          pattern=LinePattern.Dash)}),
    Documentation(info="<html>
<p>Upright cylinder with a flat bottom and a half sphere on top. With liquid in the cap up to the height <code>z</code> above its base:</p>
<h4>Equations</h4>
<pre>V_liquid = V_1 + pi*(r_2^2*z - z^3/3)
level = h_1 + z
surfaceArea_WL = A_1w + 2*pi*r_2*z
surfaceArea_VL = pi*(r_2^2 - z^2)</pre>
<p>with the height <code>h_1</code>, the volume <code>V_1</code> and the side area <code>A_1w</code> of the cylinder, and the radius <code>r_2</code> of the half sphere.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A liquid volume larger than the vessel stops the run with a message.</li>
</ul>
</html>"));
end Traditional_topcap;
