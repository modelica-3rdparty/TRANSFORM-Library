within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel;
model Cylinder "Cylinder | Vertical or horizontal"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.GenericVolume(
    V_liquid(start=pi*r_inner^2*length/2),
    level_0=if orientation == "Vertical" then length/2 else r_inner,
    level_meas_min=-level_0,
    level_meas_max=(if orientation == "Vertical" then length else 2*r_inner) - level_0);
  parameter String orientation="Vertical" "Orientation of volume" annotation(choices(choice="Vertical",choice="Horizontal"));
  parameter SI.Length length=0 "Length";
  parameter SI.Length r_inner=1 "Internal radius";
  parameter SI.Length th_wall=0 "Wall thickness";
  final parameter SI.Length r_outer = r_inner + th_wall "Outer radius of cylinder";
equation
   assert(noEvent(level > (if orientation == "Vertical" then -1e-6*length else 2e-5*r_inner)), "Empty cylinder: no liquid is left in the vessel.");
   assert(noEvent(if orientation == "Vertical" then V_liquid <= V*(1 + 1e-6) else level < 2*r_inner*(1 - 1e-5)), "Full cylinder: more liquid than the vessel holds");
  V = pi*r_inner^2*length;
  surfaceArea = 2*pi*r_inner*length + 2*pi*r_inner^2;
  if orientation == "Vertical" then
    V_liquid = pi*r_inner^2*level;
    surfaceArea_WL = 2*pi*r_inner*level + pi*r_inner^2;
    surfaceArea_VL = pi*r_inner^2;
  elseif orientation == "Horizontal" then
    V_liquid = length*(r_inner^2*acos((r_inner-level)/r_inner) - (r_inner-level)*sqrt(level*(2*r_inner-level)));
    surfaceArea_WL = 2*V_liquid/length + noEvent(if level<=r_inner then 2*r_inner*acos((r_inner-level)/r_inner) else 2*r_inner*(pi - acos((level-r_inner)/r_inner)))*length;
    surfaceArea_VL = 2*sqrt(r_inner^2-abs(r_inner-level)^2)*length;
  else
    assert(false,"Unknown cylinder orientation");
  end if;
  V_wall = pi*(r_outer^2-r_inner^2)*length + 2*pi*r_outer^2*th_wall;
  surfaceArea_outer = 2*pi*r_outer*(length + 2*th_wall) + 2*pi*r_outer^2;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Closed cylinder with flat ends, standing or lying, that finds the level and the areas from the liquid volume <code>V_liquid</code>. <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder\">TwoVolume_withLevel.Cylinder</a> is the same vessel for a liquid and a vapor volume.</p>
<ul>
<li><code>level</code> is counted from the bottom, <code>level_meas</code> from <code>level_0</code>, which is the mid-height of the cylinder unless given: <code>level_meas</code> is then zero in a half-full vessel and negative below that. <code>level_meas_percentage</code> is 0 in an empty and 100 in a full vessel, unless other limits are given; they change only this value.</li>
<li>The run stops when there is more liquid than the vessel holds, and when the level falls below the bottom, in a lying vessel as soon as it reaches it.</li>
<li><code>surfaceArea_WL</code> is the part of the inner wall below the level, with the ends. <code>surfaceArea_VL</code> is the free surface.</li>
<li><code>surfaceArea_outer</code> is the whole outer surface: the end plates have the thickness <code>th_wall</code> of the shell, so the outer length is <code>length + 2*th_wall</code>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/Volume_withLevel/Cylinder.html\">Shape of a vessel with a level</a> (web page).</p>
</html>"));
end Cylinder;
