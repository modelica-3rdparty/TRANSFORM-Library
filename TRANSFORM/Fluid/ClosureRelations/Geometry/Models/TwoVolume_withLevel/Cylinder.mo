within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel;
model Cylinder "Cylinder | Vertical or horizontal"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.GenericVolume(
      V_liquid(start=V_liquid_start),
      V_vapor(start=V_vapor_start),
      level_0 = if orientation == "Vertical" then length/2 else r_inner,
      level_meas_min = -level_0,
      level_meas_max = (if orientation == "Vertical" then length else 2*r_inner) - level_0,
      V_liquid_start = if orientation == "Vertical" then pi*r_inner^2*level_in else length*(r_inner^2*acos((r_inner-level_in)/r_inner) - (r_inner-level_in)*sqrt(level_in*(2*r_inner-level_in))),
      V_vapor_start = pi*r_inner^2*length - V_liquid_start);
  parameter String orientation="Vertical" "Orientation of volume" annotation(choices(choice="Vertical",choice="Horizontal"));
  parameter SI.Length length=0 "Length";
  parameter SI.Length r_inner=1 "Internal radius";
  parameter SI.Length th_wall=0 "Wall thickness";
  final parameter SI.Length r_outer = r_inner + th_wall "Outer radius of cylinder";
protected
  final parameter SI.Length level_in = max(0, min(level_start, if orientation == "Vertical" then length else 2*r_inner)) "Start level inside the vessel";
equation
   assert(level > (if orientation == "Vertical" then -1e-6*length else 0), "Empty cylinder: no liquid is left in the vessel.");
   assert(V - V_liquid > 0, "Full cylinder: liquid measured level is too high");
   // Only a warning: many vessels do not use V_vapor. Those that do stop the run themselves
   assert(V_vapor > -1e-6*V or V <= V_displaced, "Full cylinder: the liquid and the parts inside, such as tubes, together fill the vessel. Check their number and size.", AssertionLevel.warning);
  V = pi*r_inner^2*length;
  surfaceArea = 2*pi*r_inner*length + 2*pi*r_inner^2;
  if orientation == "Vertical" then
    V_liquid =pi*r_inner^2*level;
    surfaceArea_WL = 2*pi*r_inner*level + pi*r_inner^2;
    surfaceArea_VL = pi*r_inner^2;
  elseif orientation == "Horizontal" then
    V_liquid = length*(r_inner^2*acos((r_inner-level)/r_inner) - (r_inner-level)*sqrt(level*(2*r_inner-level)));
    surfaceArea_WL = 2*V_liquid/length + noEvent(if level<=r_inner then 2*r_inner*acos((r_inner-level)/r_inner) else 2*r_inner*(pi - acos((level-r_inner)/r_inner)))*length;
    surfaceArea_VL = 2*sqrt(r_inner^2-abs(r_inner-level)^2)*length;
  else
    assert(false,"Unknown cylinder orientation");
  end if;
  V_vapor = V - V_liquid - V_displaced;
  V_wall = pi*(r_outer^2-r_inner^2)*length + 2*pi*r_outer^2*th_wall;
  surfaceArea_WV = surfaceArea - surfaceArea_WL;
  surfaceArea_outer = 2*pi*r_outer*(length + 2*th_wall) + 2*pi*r_outer^2;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Closed cylinder with flat ends, standing or lying, that finds the level and the areas from the liquid volume <code>V_liquid</code>. The rest of the vessel is vapor.</p>
<p><code>level</code> is counted from the bottom, <code>level_meas</code> from <code>level_0</code>, which is the mid-height of the cylinder unless given: <code>level_meas</code> is then zero in a half-full vessel and negative below that. <code>level_meas_percentage</code> is 0 in an empty and 100 in a full vessel, unless other limits are given; they change only this value.</p>
<p><code>surfaceArea_outer</code> is the whole outer surface: the end plates have the thickness <code>th_wall</code> of the shell, so the outer length is <code>length + 2*th_wall</code>.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/TwoVolume_withLevel/Cylinder.html\">Shape of a vessel with a level</a> (web page).</p>
</html>"));
end Cylinder;
