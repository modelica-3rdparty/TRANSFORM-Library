within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel;
model Cylinder_hemisphericalHeads "Upright cylinder with a hemisphere at each end | Sphere"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.GenericVolume(
    V_liquid(start=V_head + pi*r_inner^2*length/2),
    level(start=length/2 + r_inner),
    level_0=0,
    level_meas_min=-level_0,
    level_meas_max=length + 2*r_inner - level_0);
  parameter SI.Length length=0 "Length of the straight part, 0 for a sphere";
  parameter SI.Length r_inner=1 "Internal radius";
  parameter SI.Length th_wall=0 "Wall thickness";
  final parameter SI.Length r_outer=r_inner + th_wall "Outer radius";
protected
  final parameter SI.Volume V_head=2/3*pi*r_inner^3 "Volume of one hemisphere";
  SI.Length depths[3]=smooth(0, noEvent({min(level, r_inner),max(0, min(level - r_inner, length)),max(0, level - r_inner - length)}))
    "Liquid in the lower hemisphere, the straight part and the upper hemisphere";
equation
  assert(noEvent(level > 1e-5*(length + 2*r_inner)), "Empty vessel: no liquid is left in it.");
  assert(noEvent(level < (1 - 1e-5)*(length + 2*r_inner)), "Full vessel: more liquid than the vessel holds.");
  V = 2*V_head + pi*r_inner^2*length;
  // Lower hemisphere, straight part and upper hemisphere: what is filled of each
  V_liquid = smooth(2, pi*depths[1]^2*(r_inner - depths[1]/3) + pi*r_inner^2*depths[2] + pi*depths[3]*(r_inner^2 - depths[3]^2/3));
  surfaceArea_VL = pi*(r_inner^2 - (r_inner - depths[1])^2 - depths[3]^2);
  // The same for each height: a zone of a sphere has the area of the cylinder around it.
  surfaceArea_WL = 2*pi*r_inner*level;
  surfaceArea = 2*pi*r_inner*(length + 2*r_inner);
  V_wall = pi*(r_outer^2 - r_inner^2)*length + 4/3*pi*(r_outer^3 - r_inner^3);
  surfaceArea_outer = 2*pi*r_outer*(length + 2*r_outer);
  annotation (Documentation(info="<html>
<p>Closed upright cylinder with a hemisphere below and above it. With <code>length = 0</code> it is a sphere.</p>
<ul>
<li><code>level</code> is counted from the lowest point of the vessel. The whole height is <code>length + 2*r_inner</code>.</li>
<li>The run stops when the vessel is empty or full.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/Volume_withLevel/Cylinder.html\">Shape of a vessel with a level</a> (web page).</p>
</html>"));
end Cylinder_hemisphericalHeads;
