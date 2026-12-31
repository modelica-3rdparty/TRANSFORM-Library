within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel;
model AreaTable "Any shape | Table of the cross-section over the height"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.GenericVolume(
    V_liquid(start=0.5*sum((areas[i] + areas[i + 1])/2*dheights[i] for i in 1:n - 1)),
    level(start=heights[end]/2),
    level_0=0,
    level_meas_min=-level_0,
    level_meas_max=heights[end] - level_0);
  parameter SI.Length heights[:]={0,1} "Heights above the bottom, the first one 0, increasing";
  parameter SI.Area areas[size(heights, 1)]={1,1} "Cross-sections at the heights, linear between them";
  parameter SI.Length th_wall=0 "Wall thickness, small against the vessel";
protected
  final parameter Integer n=size(heights, 1) "Number of heights";
  final parameter SI.Length dheights[n - 1]=heights[2:n] - heights[1:n - 1] "Heights of the sections";
  final parameter Real slopes[n - 1](each unit="m")=(areas[2:n] - areas[1:n - 1])./{max(dheights[i], Modelica.Constants.small) for i in 1:n - 1} "Change of the cross-section with height";
  SI.Length depths[n - 1] "Liquid in each section";
  // Slant surface of a section with a round cross-section: the integral of sqrt(4*pi*A + slope^2) over the height
  Real u_bottom[n - 1](each unit="m")=sqrt(4*pi*areas[1:n - 1] + slopes.^2);
  Real u_level[n - 1](each unit="m")=sqrt(4*pi*(areas[1:n - 1] + slopes.*depths) + slopes.^2);
  final parameter Real u_top[n - 1](each unit="m")=sqrt(4*pi*areas[2:n] + slopes.^2);
equation
  assert(n > 1 and abs(heights[1]) < Modelica.Constants.eps and min(dheights) > 0, "heights needs two values or more. The first one has to be 0, and they have to increase.");
  assert(min(areas) >= 0 and min({areas[i] + areas[i + 1] for i in 1:n - 1}) > 0 and (n < 3 or min(areas[2:n - 1]) > 0), "areas has to be above 0. Only the first and the last one can be 0.");
  assert(noEvent(level > 1e-5*heights[n]), "Empty vessel: no liquid is left in it.");
  assert(noEvent(level < (1 - 1e-5)*heights[n]), "Full vessel: more liquid than the vessel holds.");
  // The lowest section goes on below the bottom and the highest one above the top, so that the message comes before a division by zero.
  for i in 1:n - 1 loop
    depths[i] = smooth(0, noEvent(if i > 1 and level < heights[i] then 0 elseif i < n - 1 and level >= heights[i + 1] then dheights[i] else level - heights[i]));
  end for;
  V = sum((areas[i] + areas[i + 1])/2*dheights[i] for i in 1:n - 1);
  V_liquid = smooth(1, sum((areas[i] + slopes[i]*depths[i]/2)*depths[i] for i in 1:n - 1));
  surfaceArea_VL = areas[1] + sum(slopes[i]*depths[i] for i in 1:n - 1);
  surfaceArea_WL = areas[1] + sum(2/3*depths[i]*(u_level[i]^2 + u_level[i]*u_bottom[i] + u_bottom[i]^2)/(u_level[i] + u_bottom[i]) for i in 1:n - 1);
  surfaceArea = areas[1] + areas[end] + sum(2/3*dheights[i]*(u_top[i]^2 + u_top[i]*u_bottom[i] + u_bottom[i]^2)/(u_top[i] + u_bottom[i]) for i in 1:n - 1);
  V_wall = surfaceArea*th_wall;
  surfaceArea_outer = surfaceArea;
  annotation (Documentation(info="<html>
<p>Vessel of any shape, given by its cross-section at some heights. Between them the cross-section is linear, and the volume is its exact integral.</p>
<ul>
<li><code>level</code> is counted from the bottom.</li>
<li>The surfaces of the wall are those of a round vessel with this cross-section. The wall is thin: its outer surface is the inner one.</li>
<li>For a round bottom, start with a cross-section of 0 and give some heights close to it.</li>
<li>The run stops when the vessel is empty or full.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/Volume_withLevel/Cylinder.html\">Shape of a vessel with a level</a> (web page).</p>
</html>"));
end AreaTable;
