within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2;
model GenericPipe "Generic with two walls | Values for each volume"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe;
  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner=sum(perimeters .* dlengths)/(sum(dlengths)*2*Modelica.Constants.pi),
    ths_wall=fill(0.01, nZ),
    drs=fillArray_1D(ths_wall/nR, nR),
    drs_2=fillArray_1D(ths_wall_2/nR_2, nR_2),
    dzs=fillArray_1D(dlengths, nR),
    dzs_2=fillArray_1D(dlengths, nR_2));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Pipe_Wall.GenericPipe</code>, with a second wall around the first, for example insulation. The outer wall has its own thickness <code>ths_wall_2</code> and number of radial nodes <code>nR_2</code>.</p>
<h4>Use</h4>
<ul>
<li>The outer wall is as thick as the inner one unless <code>ths_wall_2</code> is set.</li>
</ul>
</html>"));
end GenericPipe;
