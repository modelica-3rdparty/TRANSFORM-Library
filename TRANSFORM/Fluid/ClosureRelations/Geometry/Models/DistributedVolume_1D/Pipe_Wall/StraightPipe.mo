within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
model StraightPipe "Straight pipe with wall | Constant cross section"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe;
  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner = perimeter/(2*Modelica.Constants.pi),
    final ths_wall=fill(sum(dr), nZ),
    final drs=transpose(fillArray_1D(dr, nZ)),
    final dzs=fillArray_1D(dlengths, nR));
  input SI.Length th_wall = 0.01 "Wall thickness; or give dr"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dr[nR](each min=0) = fill(th_wall/nR,nR) "Radial thickness of each radial wall node"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Pipe_Wall.GenericPipe</code>, for a pipe with one cross section and a wall of one thickness.</p>
<h4>Equations</h4>
<pre>r_inner = perimeter/(2*pi)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Where the section is not round, the wall is that of a round pipe with the same wetted perimeter; set <code>r_inner</code> for another radius, for example that of the outer wall of an annulus.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give <code>th_wall</code>, or <code>dr</code> for radial nodes of unequal thickness; the wall is then as thick as their sum.</li>
<li>The radius does not depend on <code>surfaceArea</code>: the wetted wall may be divided over several transfer surfaces.</li>
</ul>
</html>"));
end StraightPipe;
