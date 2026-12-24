within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume;
model Cylinder_specifyDiameter "Cylinder | From its diameter"
  import Modelica.Constants.pi;
  input SI.Length length = 1.0 "Cylinder length" annotation (Dialog(group="Inputs"));
  input SI.Length dimension = 0.0 "Cylinder diameter" annotation (Dialog(group="Inputs"));
  SI.Area crossArea = 0.25*pi*dimension^2 "Cross sectional area";
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume(
     final V=crossArea*length, dheight=length*sin(angle));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Size of a well-mixed cylindrical volume.</p>
<h4>Equations</h4>
<pre>V = pi/4*dimension^2*length
dheight = length*sin(angle)</pre>
<h4>Use</h4>
<ul>
<li>Set <code>dimension</code>: the volume is zero with the default.</li>
</ul>
</html>"));
end Cylinder_specifyDiameter;
