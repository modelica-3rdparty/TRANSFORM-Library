within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2;
partial model PartialPipeWithWall "Base geometry model of an inner and an outer wall"
  parameter Integer nR(min=1) = 1 "# of radial nodes in the inner wall";
  parameter Integer nR_2(min=1) = 1 "# of radial nodes in the outer wall";
  parameter Integer nZ(min=1) = 1 "# of axial nodes in a wall";
  input SI.Length r_inner "Inner radius of the inner wall, from the shape of the pipe unless given"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length ths_wall[nZ] "Inner wall thickness at each axial node; or give drs"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length ths_wall_2[nZ]=ths_wall "Outer wall thickness at each axial node; or give drs_2"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length drs[nR,nZ](each min=0) "Radial thickness of each inner wall node"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length drs_2[nR_2,nZ](each min=0) "Radial thickness of each outer wall node"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dzs[nR,nZ](each min=0) "Axial length of each inner wall node"
    annotation (Dialog(group="Inputs: Wall"));
  input SI.Length dzs_2[nR_2,nZ](each min=0) "Axial length of each outer wall node"
    annotation (Dialog(group="Inputs: Wall"));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the pipe shapes with two walls: as <code>Pipe_Wall.PartialPipeWithWall</code>, with a second set of inputs, ending in <code>_2</code>, for a wall around the first. The inner radius of the second wall is not an input, because the pipe model starts it where the first wall ends.</p>
</html>"));
end PartialPipeWithWall;
