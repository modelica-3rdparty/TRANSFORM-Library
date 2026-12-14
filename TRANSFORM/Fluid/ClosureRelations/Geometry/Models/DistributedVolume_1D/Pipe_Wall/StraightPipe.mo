within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
model StraightPipe "Straight pipe with wall | Constant cross section"
  import TRANSFORM;
  import TRANSFORM.Math.fillArray_1D;
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe;
  extends PartialPipeWithWall(
    final nZ=nV,
    r_inner = surfaceArea[1]/(length*2*Modelica.Constants.pi),
    final ths_wall=fill(th_wall, nZ),
    final drs=transpose(fillArray_1D(dr, nZ)),
    final dzs=fillArray_1D(dlengths, nR));
  input SI.Length th_wall = 0.01 "Wall thickness; or give dr"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dr[nR](each min=0) = fill(th_wall/nR,nR) "Radial thickness of each radial wall node"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end StraightPipe;
