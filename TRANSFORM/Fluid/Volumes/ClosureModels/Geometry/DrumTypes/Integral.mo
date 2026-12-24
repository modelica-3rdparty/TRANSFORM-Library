within TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes;
model Integral "Two cylinders | Flat bottom | Hemispherical top"
  extends TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes.PartialDrumType;
  parameter SI.Length r_1 "Region 1 radius" annotation(Dialog(group="Region 1: Bottom Cylinder"));
  parameter SI.Height h_1 "Region 1 height" annotation(Dialog(group="Region 1: Bottom Cylinder"));
  parameter SI.Length r_2 "Region 2 radius" annotation(Dialog(group="Region 2: Middle Cylinder"));
  parameter SI.Height h_2 "Region 2 height" annotation(Dialog(group="Region 2: Middle Cylinder"));
  parameter SI.Length r_3 "Region 3 radius" annotation(Dialog(group="Region 3: Top Spherical Cap"));
  SI.Area A_1c = pi*r_1^2 "Region 1 cross section";
  SI.Area A_2c = pi*r_2^2 "Region 2 cross section";
  SI.Volume V_1 = A_1c*h_1 "Region 1 volume";
  SI.Volume V_2 = A_2c*h_2 "Region 2 volume";
  SI.Volume V_3 = 0.5*4/3*pi*r_3^3 "Region 3 volume";
  SI.Area A_1w = 0 "Region 1 total wall surface area (not counted)"; //2*pi*r_1*h_1
  SI.Area A_2w = 2*pi*r_2*h_2 "Region 2 total wall surface area";
  SI.Area A_3w = 0.5*4*pi*r_3^2 "Region 3 total wall surface area";
  SI.Height  height_total = h_1 + h_2 + r_3 "Total vessel height";
algorithm
  V_total :=V_1 + V_2 + V_3;
  // Level in a cap: the root of the cubic V = pi*(r^2*z - z^3/3), written for the whole cap. The limit of 1
  // is for rounding in an empty or full cap.
  assert(noEvent(V_liquid <= (1 + 1e-6)*V_total), "The liquid volume is larger than the vessel");
  surfaceArea_Wall_total :=A_1w + A_2w + A_3w;
  crossArea_liquid :=1;
  crossArea_vapor :=1;
  level :=smooth(1, noEvent(if V_liquid < V_1 then V_liquid/A_1c elseif (
    V_liquid >= V_1 and V_liquid <= V_1 + V_2) then (V_liquid - V_1)/A_2c
     + h_1 else h_2 + h_1 + 2*r_3*sin(asin(min(1, (V_liquid - V_1 - V_2)/V_3))/3)));
  level_vapor := height_total - level;
  surfaceArea_VL :=smooth(1, noEvent(if V_liquid < V_1 then A_1c elseif (
    V_liquid >= V_1 and V_liquid <= V_1 + V_2) then A_2c else pi*(r_3^2
     - (level - h_2 - h_1)^2)));
  surfaceArea_WL :=smooth(1, noEvent(if V_liquid < V_1 then 0 elseif (
    V_liquid >= V_1 and V_liquid <= V_1 + V_2) then 0 + 2*pi*r_2*(level
     - h_1) else 0 + A_2w + A_3w - 2*pi*r_3*(r_3 - (level - h_2 - h_1))));
  Region :=noEvent(if level < h_1 then 1 elseif (level >= h_1 and level
     <= h_2 + h_1) then 2 else 3);
  surfaceArea_WV :=surfaceArea_Wall_total - surfaceArea_WL;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}),       graphics={
        Rectangle(
          extent={{-30,-40},{30,-100}},
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor={222,173,48},
          fillPattern=FillPattern.Solid),
        Line(points={{-52,-18}}, color={0,0,0}),
        Ellipse(
          extent={{50,100},{-50,0}},
          fillColor={222,173,48},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-50,50},{50,-40}},
          pattern=LinePattern.None,
          fillColor={193,105,3},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Line(
          points={{0,-100},{0,100}},
          color={0,0,0},
          pattern=LinePattern.Dash)}), Documentation(info="<html>
<p>Vessel with two cylinders of different radius and a hemispherical cap, for a pressurizer that is part of the reactor vessel. The wall of the lower cylinder is not counted in the wall areas, so no heat passes through it.</p>
</html>"));
end Integral;
