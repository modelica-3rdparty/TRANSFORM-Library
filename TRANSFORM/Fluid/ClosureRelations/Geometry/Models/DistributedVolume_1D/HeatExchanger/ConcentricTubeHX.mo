within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
model ConcentricTubeHX "Concentric tube heat exchanger"
  input SI.Diameter D_o_shell=4*crossAreaEmpty_shell/perimeterEmpty_shell  "Outer diameter of the empty shell-side flow area"
    annotation(Dialog(tab="Shell Side",group="Inputs"));
  input SI.Area crossAreaEmpty_shell = 0.25*pi*D_o_shell^2 "Cross-sectional area of an empty shell (i.e., no tubes)"
    annotation(Dialog(tab="Shell Side",group="Inputs"));
  input SI.Length perimeterEmpty_shell = pi*D_o_shell "Wetted perimeter of an empty shell (i.e., no tubes)"
    annotation(Dialog(tab="Shell Side",group="Inputs"));
  extends StraightPipeHX(
  final nTubes=1,
  surfaceArea_tube={if i ==1 then perimeter_tube*length_tube else 0 for i in 1:nSurfaces_tube},
  surfaceArea_shell={if i == 1 then pi*D_o_tube*length_tube else 0 for i in 1:nSurfaces_shell},
  final dimension_shell = 4*crossAreaNew_shell/perimeterNew_shell,
  final crossArea_shell=crossAreaNew_shell,
  final perimeter_shell=perimeterNew_shell,
  final length_shell=length_tube);
  // Translate input parameters to best estimate of dimensions for closure models (i.e., flow and heat transfer models)
protected
  SI.Area crossAreaNew_shell = crossAreaEmpty_shell-0.25*pi*D_o_tube^2 "Cross-sectional flow area of shell";
  SI.Length perimeterNew_shell = perimeterEmpty_shell + pi*D_o_tube "Wetted perimeter of shell";
equation
  assert(crossAreaNew_shell > 0, "Cross flow area of tubes is greater than the area of the empty shell");
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One tube inside another. The tube side is the inner tube, the shell side the ring between its outer wall and the outer tube. Both sides have the length <code>length_tube</code>.</p>
<h4>Equations</h4>
<pre>crossArea_shell = crossAreaEmpty_shell - pi/4*D_o_tube^2
perimeter_shell = perimeterEmpty_shell + pi*D_o_tube</pre>
<h4>Use</h4>
<ul>
<li><code>D_o_shell</code> is the inner diameter of the outer tube.</li>
<li>Heat passes only through the wall of the inner tube. The wall of the outer tube wets the shell-side flow but is not part of the heat exchanger.</li>
</ul>
</html>"));
end ConcentricTubeHX;
