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
        coordinateSystem(preserveAspectRatio=false)));
end GenericPipe;
