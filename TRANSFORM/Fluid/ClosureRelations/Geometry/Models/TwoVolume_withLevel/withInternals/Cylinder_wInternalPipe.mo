within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
model Cylinder_wInternalPipe "Cylinder with internal tubes | Vertical or horizontal"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder(
      V_displaced = V_internals,
      V_vapor_start = pi*r_inner^2*length - nTubes*pi*r_tube_outer^2*length_tube - V_liquid_start);
  parameter Real nTubes=1 "Total # of parallel tubes"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length length_tube=length "Effective length of one tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length r_tube_inner=0.01 "Inner radius of an internal tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length th_tube=0.001 "Wall thickness of an internal tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  extends PartialWithInternals(
  surfaceAreaInt_WInt=nTubes*2*pi*r_tube_inner*length_tube,
  surfaceAreaInt_WExt=nTubes*2*pi*r_tube_outer*length_tube,
  V_internals=VInt);
  final parameter SI.Length r_tube_outer=r_tube_inner+th_tube "Outer radius of an internal tube";
  SI.Volume VInt "Total volume of the internal tubes, bore included";
equation
  assert(V-VInt > 0, "Internal structure volume is greater than the component volume");
  VInt = nTubes*pi*r_tube_outer^2*length_tube;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The vessel <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder\">Cylinder</a>, upright or lying, with a bundle of <code>nTubes</code> equal tubes inside.</p>
<h4>Equations</h4>
<pre>surfaceAreaInt_WInt = nTubes*2*pi*r_tube_inner*length_tube
surfaceAreaInt_WExt = nTubes*2*pi*r_tube_outer*length_tube
V_internals = nTubes*pi*r_tube_outer^2*length_tube</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The tubes are taken to lie above the liquid. They change neither the level nor the areas of the liquid; <code>V_vapor</code> and <code>V_vapor_start</code> are less by their volume.</li>
<li>The volume of the tubes includes their bore. They must fit in the vessel, together with the liquid. If they do not, a warning appears, and a vessel that calculates with the vapor space stops the run. Tubes that alone need more than the vessel always stop it.</li>
<li>For tubes with bends, <code>length_tube</code> may be longer than the vessel.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/Geometry/Models/TwoVolume_withLevel/withInternals/Cylinder_wInternalPipe.html\">Shape of a vessel with a level</a> (web page).</p>
</html>"));
end Cylinder_wInternalPipe;
