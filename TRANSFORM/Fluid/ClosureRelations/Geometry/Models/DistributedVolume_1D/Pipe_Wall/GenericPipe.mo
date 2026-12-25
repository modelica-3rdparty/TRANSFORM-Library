within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
model GenericPipe "Generic with wall | Values for each volume"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe;
  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner=sum(perimeters .* dlengths)/(sum(dlengths)*2*Modelica.Constants.pi),
    ths_wall=fill(0.01, nZ),
    drs=fillArray_1D(ths_wall/nR, nR),
    dzs=fillArray_1D(dlengths, nR));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Shape of a flow path as in <code>DistributedVolume_1D.GenericPipe</code>, with the shape of a round wall around it for a pipe model with a wall.</p>
<h4>Equations</h4>
<pre>r_inner = sum(perimeters*dlengths)/(2*pi*sum(dlengths))</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The wall has one inner radius over its whole length, the mean of all volumes. Where the bore changes, or the section is not round, the wall is that of a round pipe with the same mean wetted perimeter; set <code>r_inner</code> for another radius.</li>
<li>With <code>drs</code> given, the wall is as thick as their sum, and <code>ths_wall</code> does not follow: give both.</li>
</ul>
</html>"));
end GenericPipe;
