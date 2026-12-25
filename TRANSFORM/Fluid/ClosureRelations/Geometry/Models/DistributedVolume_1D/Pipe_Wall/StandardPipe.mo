within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
model StandardPipe "StandardPipe | Uses NPS schedules"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StandardPipe;

  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner = nps.perimeter/(2*Modelica.Constants.pi),
    final ths_wall=fill(nps.th_wall, nZ),
    final drs=transpose(fillArray_1D(dr, nZ)),
    final dzs=fillArray_1D(dlengths, nR));
    extends Icons.UnderConstruction;
  input SI.Length dr[nR](each min=0) = fill(nps.th_wall/nR,nR) "Wall unit volume lengths of r-dimension"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Documentation(info="<html>
<p><b>Under construction.</b> This class is still being developed: any release may change, move or remove it without a deprecation period.</p>
<p><a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StandardPipe\">StandardPipe</a> together with its wall, which has <code>nR</code> nodes along the radius and one along the pipe for each volume.</p>
<h4>Equations</h4>
<pre>r_inner = d_o/2 - th_wall
drs = th_wall/nR</pre>
<h4>Use</h4>
<ul>
<li>For radial nodes of unequal thickness set <code>dr</code>; their sum must be the thickness of the pipe size.</li>
</ul>
</html>"), Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end StandardPipe;
