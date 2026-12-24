within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall;
partial model PartialPipeWithWall "Base pipe wall geometry model"
  parameter Integer nR(min=1) = 1 "# of radial nodes in the wall";
  parameter Integer nZ(min=1) = 1 "# of axial nodes in a wall";
  input SI.Length r_inner "Wall inner radius, from the first transfer surface unless given"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length ths_wall[nZ] "Wall thickness at each axial node; or give drs"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length drs[nR,nZ](each min=0) "Radial thickness of each wall node"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dzs[nR,nZ](each min=0) "Axial length of each wall node"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialPipeWithWall;
