within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume;
model Cylinder "Cylinder | From its cross-sectional area"
  import Modelica.Constants.pi;
  input SI.Length length = 1.0 "Cylinder length" annotation (Dialog(group="Inputs"));
  input SI.Area crossArea = 0.0 "Cross sectional area" annotation (Dialog(group="Inputs"));
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume(
     final V=crossArea*length, dheight=length*sin(angle));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Size of a well-mixed volume with the same cross section over its length. The section need not be round.</p>
<h4>Equations</h4>
<pre>V = crossArea*length
dheight = length*sin(angle)</pre>
<h4>Use</h4>
<ul>
<li>Set <code>crossArea</code>: the volume is zero with the default. <code>Cylinder_specifyDiameter</code> takes a diameter instead.</li>
</ul>
</html>"));
end Cylinder;
